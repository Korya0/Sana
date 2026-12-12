import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/core/utils/high_frequency_bloc.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/use_cases/calculate_qibla_direction_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_compass_sensor_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_location_permission_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_compass_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_location_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_app_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_location_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/request_location_permission_use_case.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class QiblaCubit extends Cubit<QiblaState>
    with WidgetsBindingObserver
    implements HighFrequencyBloc {
  QiblaCubit({
    required CheckCompassSensorUseCase checkCompassSensor,
    required CheckLocationPermissionUseCase checkLocationPermission,
    required RequestLocationPermissionUseCase requestLocationPermission,
    required CalculateQiblaDirectionUseCase calculateQiblaDirection,
    required GetCompassStreamUseCase getCompassStream,
    required GetLocationStreamUseCase getLocationStream,
    required OpenAppSettingsUseCase openAppSettings,
    required OpenLocationSettingsUseCase openLocationSettings,
    AppLogger logger = const AppLogger(),
  }) : _checkCompassSensor = checkCompassSensor,
       _checkLocationPermission = checkLocationPermission,
       _requestLocationPermission = requestLocationPermission,
       _calculateQiblaDirection = calculateQiblaDirection,
       _getCompassStream = getCompassStream,
       _getLocationStream = getLocationStream,
       _openAppSettings = openAppSettings,
       _openLocationSettings = openLocationSettings,
       _logger = logger,
       super(const QiblaInitial()) {
    WidgetsBinding.instance.addObserver(this);
  }

  final CheckCompassSensorUseCase _checkCompassSensor;
  final CheckLocationPermissionUseCase _checkLocationPermission;
  final RequestLocationPermissionUseCase _requestLocationPermission;
  final CalculateQiblaDirectionUseCase _calculateQiblaDirection;
  final GetCompassStreamUseCase _getCompassStream;
  final GetLocationStreamUseCase _getLocationStream;
  final OpenAppSettingsUseCase _openAppSettings;
  final OpenLocationSettingsUseCase _openLocationSettings;
  final AppLogger _logger;

  StreamSubscription<Result<CompassSensorData>>? _compassSubscription;
  StreamSubscription<Result<QiblaLocation>>? _locationSubscription;
  bool _isRecalculating = false;

  // Initialize
  Future<void> initialize() async {
    if (isClosed) return;

    final sensorResult = await _checkCompassSensor();
    if (isClosed) return;

    switch (sensorResult) {
      case Success(data: final hasSensor):
        if (!hasSensor) {
          emit(const QiblaUnsupported(AppStrings.qiblaUnsupportedMessage));
          return;
        }
      case FailureResult(:final failure):
        emit(QiblaUnsupported(failure.message));
        return;
    }

    final permissionResult = await _checkLocationPermission();
    if (isClosed) return;

    switch (permissionResult) {
      case Success(data: final status):
        if (status == LocationPermissionStatus.granted) {
          await startTracking();
        } else if (status == LocationPermissionStatus.permanentlyDenied) {
          emit(const QiblaDenied(AppStrings.locationPermissionDeniedTitle));
        } else {
          emit(const QiblaPermission());
        }
      case FailureResult():
        emit(const QiblaPermission());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(recheckOnResume());
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      // Stop sensor work in the background; resumed restarts it via recheck.
      unawaited(_cancelSubscriptions());
    }
  }

  // Recheck
  Future<void> recheckOnResume() async {
    if (isClosed) return;
    if (state is QiblaInitial ||
        state is QiblaPermission ||
        state is QiblaLoading ||
        state is QiblaUnsupported) {
      return;
    }

    final result = await _checkLocationPermission();
    if (isClosed) return;

    final isGranted = switch (result) {
      Success(data: final status) => status == LocationPermissionStatus.granted,
      FailureResult() => false,
    };

    if (isGranted) {
      await startTracking();
      return;
    }

    if (state is! QiblaDenied) {
      emit(const QiblaDenied(AppStrings.locationPermissionDeniedTitle));
    }
  }

  // Request permission
  Future<void> requestPermission() async {
    if (isClosed) return;

    emit(const QiblaLoading());

    final result = await _requestLocationPermission();
    if (isClosed) return;

    switch (result) {
      case Success(data: final status):
        if (status == LocationPermissionStatus.granted) {
          await startTracking();
        } else {
          emit(const QiblaDenied(AppStrings.locationPermissionDeniedTitle));
        }
      case FailureResult(:final failure):
        emit(QiblaDenied(failure.message));
    }
  }

  // Start tracking
  Future<void> startTracking() async {
    if (isClosed) return;

    emit(const QiblaLoading());

    await _cancelSubscriptions();
    if (isClosed) return;

    final result = await _calculateQiblaDirection();
    if (isClosed) return;

    switch (result) {
      case Success(data: final qibla):
        emit(QiblaCompass(entity: qibla));

        _listenToSensors();
        _listenToLocationUpdates();

      case FailureResult(:final failure):
        emit(QiblaFailed(failure.message));
    }
  }

  void _listenToSensors() {
    _compassSubscription = _getCompassStream().listen(
      (result) {
        if (isClosed) return;
        final sensorData = switch (result) {
          Success(data: final data) => data,
          FailureResult() => null,
        };
        if (sensorData == null) return;

        final currentState = state;
        if (currentState is! QiblaCompass) return;

        final current = currentState.entity;
        final updated = current.copyWith(
          phoneHeading: sensorData.heading,
          tilt: sensorData.tilt,
          isLowAccuracy: sensorData.isLowAccuracy,
        );

        emit(QiblaCompass(entity: updated));
      },
      onError: (error, stackTrace) {
        // Failures are logged where they are created
        if (error is Failure) return;
        _logger.error(
          'QiblaCubit: compass stream failed',
          error: error,
          stackTrace: stackTrace,
          report: false,
        );
      },
    );
  }

  void _listenToLocationUpdates() {
    _locationSubscription = _getLocationStream().listen(
      (result) async {
        if (isClosed) return;
        if (result is FailureResult) return;
        // One calculation at a time: drop events that arrive while the
        // direction is being recalculated so the last result cannot win
        // out of order.
        if (_isRecalculating) return;

        _isRecalculating = true;
        try {
          final qiblaResult = await _calculateQiblaDirection();
          if (isClosed) return;

          final currentState = state;
          if (currentState is! QiblaCompass) return;
          if (qiblaResult case Success(data: final newQibla)) {
            final current = currentState.entity;
            final merged = newQibla.copyWith(
              phoneHeading: current.phoneHeading,
              tilt: current.tilt,
              isLowAccuracy: current.isLowAccuracy,
            );
            emit(QiblaCompass(entity: merged));
          }
        } finally {
          _isRecalculating = false;
        }
      },
      onError: (error, stackTrace) {
        // Failures are logged where they are created
        if (error is Failure) return;
        _logger.error(
          'QiblaCubit: location stream failed',
          error: error,
          stackTrace: stackTrace,
          report: false,
        );
      },
    );
  }

  Future<void> openAppSettings() async {
    if (isClosed) return;
    final result = await _openAppSettings();
    if (result case FailureResult(:final failure)) {
      _logger.error(
        'QiblaCubit: openAppSettings failed',
        error: failure.message,
        report: false,
      );
    }
  }

  Future<void> openLocationSettings() async {
    if (isClosed) return;
    final result = await _openLocationSettings();
    if (result case FailureResult(:final failure)) {
      _logger.error(
        'QiblaCubit: openLocationSettings failed',
        error: failure.message,
        report: false,
      );
    }
  }

  Future<void> _cancelSubscriptions() async {
    await _compassSubscription?.cancel();
    _compassSubscription = null;
    await _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    await _cancelSubscriptions();
    return super.close();
  }
}
