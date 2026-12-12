import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/features/qibla/domain/entities/compass_sensor_data.dart';
import 'package:sana/features/qibla/domain/entities/qibla_entity.dart';
import 'package:sana/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:sana/features/qibla/domain/use_cases/calculate_qibla_direction_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_compass_sensor_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/check_location_permission_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_compass_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/get_location_stream_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_app_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/open_location_settings_use_case.dart';
import 'package:sana/features/qibla/domain/use_cases/request_location_permission_use_case.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

import '../../../../../helpers/recording_logger.dart';

// Drains the microtask queue without timers: each completed completer
// lets one round of scheduled stream deliveries and cancellations run.
// Ordering-sensitive waits below use Completer-gated fakes instead.
Future<void> _flushMicrotasks() async {
  for (var i = 0; i < 20; i++) {
    final completer = Completer<void>();
    scheduleMicrotask(completer.complete);
    await completer.future;
  }
}

void main() {
  late _FakeRepository repository;
  late RecordingLogger logger;
  late _TestableQiblaCubit cubit;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('QiblaCubit', () {
    setUp(() {
      repository = _FakeRepository();
      logger = RecordingLogger();
      cubit = _TestableQiblaCubit(
        checkCompassSensor: CheckCompassSensorUseCase(repository),
        checkLocationPermission: CheckLocationPermissionUseCase(repository),
        requestLocationPermission: RequestLocationPermissionUseCase(repository),
        calculateQiblaDirection: CalculateQiblaDirectionUseCase(repository),
        getCompassStream: GetCompassStreamUseCase(repository),
        getLocationStream: GetLocationStreamUseCase(repository),
        openAppSettings: OpenAppSettingsUseCase(repository),
        openLocationSettings: OpenLocationSettingsUseCase(repository),
        logger: logger,
      );
      repository.enqueueQibla(_qibla());
    });

    tearDown(() async {
      if (!cubit.isClosed) await cubit.close();
      await repository.dispose();
    });

    test('starts with QiblaInitial', () {
      expect(cubit.state, isA<QiblaInitial>());
    });

    test('initialize emits unsupported when no compass sensor', () async {
      repository.hasSensor = false;
      final states = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<QiblaUnsupported>()]),
      );

      await cubit.initialize();
      await states;

      expect(cubit.state, isA<QiblaUnsupported>());
      expect(
        (cubit.state as QiblaUnsupported).message,
        AppStrings.qiblaUnsupportedMessage,
      );
      expect(repository.hasSensorCalls, 1);
      expect(repository.checkPermissionCalls, 0);
    });

    test('initialize forwards sensor failure message', () async {
      repository.sensorFailure = const SensorFailure(message: 'sensor error');

      await cubit.initialize();

      expect(cubit.state, isA<QiblaUnsupported>());
      expect((cubit.state as QiblaUnsupported).message, 'sensor error');
      expect(repository.checkPermissionCalls, 0);
    });

    test('initialize emits permission when location is not granted', () async {
      repository.hasSensor = true;
      repository.permissionStatus = LocationPermissionStatus.denied;

      await cubit.initialize();

      expect(cubit.state, isA<QiblaPermission>());
      expect(repository.calculateCalls, 0);
    });

    test(
      'initialize emits denied when permission is permanently denied',
      () async {
        repository.hasSensor = true;
        repository.permissionStatus =
            LocationPermissionStatus.permanentlyDenied;

        await cubit.initialize();

        expect(cubit.state, isA<QiblaDenied>());
        expect(
          (cubit.state as QiblaDenied).message,
          AppStrings.locationPermissionDeniedTitle,
        );
        expect(repository.calculateCalls, 0);
      },
    );

    test('initialize falls back to permission when the check fails', () async {
      repository.permissionFailure = const PermissionFailure(
        message: 'permission check failed',
      );

      await cubit.initialize();

      expect(cubit.state, isA<QiblaPermission>());
      expect(repository.checkPermissionCalls, 1);
      expect(repository.calculateCalls, 0);
    });

    test('initialize emits loading then compass with entity values', () async {
      repository.permissionStatus = LocationPermissionStatus.granted;
      final states = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<QiblaLoading>(), isA<QiblaCompass>()]),
      );

      await cubit.initialize();
      await states;

      final state = cubit.state as QiblaCompass;
      expect(state.entity.phoneHeading, 10.0);
      expect(state.entity.tilt, 1.0);
      expect(state.entity.isLowAccuracy, isFalse);
      expect(state.entity.direction, 135.0);
      expect(state.entity.distanceKm, 1200.0);
      expect(repository.calculateCalls, 1);
    });

    test('initialize emits failed when direction calculation fails', () async {
      repository.permissionStatus = LocationPermissionStatus.granted;
      repository.calculationFailure = const LocationFailure(message: 'gps off');

      await cubit.initialize();

      expect(cubit.state, isA<QiblaFailed>());
      expect((cubit.state as QiblaFailed).message, 'gps off');
    });

    test('requestPermission emits loading then denied', () async {
      repository.permissionStatus = LocationPermissionStatus.denied;
      final states = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<QiblaLoading>(), isA<QiblaDenied>()]),
      );

      await cubit.requestPermission();
      await states;

      expect(
        (cubit.state as QiblaDenied).message,
        AppStrings.locationPermissionDeniedTitle,
      );
      expect(repository.requestPermissionCalls, 1);
    });

    test('requestPermission forwards permission failure message', () async {
      repository.requestFailure = const PermissionFailure(message: 'blocked');

      await cubit.requestPermission();

      expect(cubit.state, isA<QiblaDenied>());
      expect((cubit.state as QiblaDenied).message, 'blocked');
    });

    test('requestPermission emits compass when granted', () async {
      repository.permissionStatus = LocationPermissionStatus.granted;

      await cubit.requestPermission();

      expect(cubit.state, isA<QiblaCompass>());
      expect((cubit.state as QiblaCompass).entity.direction, 135.0);
    });

    test(
      'requestPermission emits denied when permanently denied',
      () async {
        repository.permissionStatus =
            LocationPermissionStatus.permanentlyDenied;

        await cubit.requestPermission();

        expect(cubit.state, isA<QiblaDenied>());
        expect(
          (cubit.state as QiblaDenied).message,
          AppStrings.locationPermissionDeniedTitle,
        );
        expect(repository.requestPermissionCalls, 1);
      },
    );

    test('startTracking emits failed with failure message', () async {
      repository.calculationFailure = const GeneralFailure(message: 'no fix');

      await cubit.startTracking();

      expect(cubit.state, isA<QiblaFailed>());
      expect((cubit.state as QiblaFailed).message, 'no fix');
    });

    test('compass stream updates heading tilt and low accuracy', () async {
      await cubit.startTracking();
      expect(cubit.state, isA<QiblaCompass>());

      final next = cubit.stream.firstWhere(
        (state) => state is QiblaCompass && state.entity.phoneHeading == 180.0,
      );
      repository.compassController.add(
        const Success(
          CompassSensorData(heading: 180.0, tilt: 9.0, isLowAccuracy: true),
        ),
      );
      final updated = (await next) as QiblaCompass;

      expect(updated.entity.phoneHeading, 180.0);
      expect(updated.entity.tilt, 9.0);
      expect(updated.entity.isLowAccuracy, isTrue);
      expect(updated.entity.direction, 135.0);
      expect(updated.entity.distanceKm, 1200.0);
    });

    test('location stream recomputes and keeps sensor values', () async {
      await cubit.startTracking();
      final sensorNext = cubit.stream.firstWhere(
        (state) => state is QiblaCompass && state.entity.phoneHeading == 42.0,
      );
      repository.compassController.add(
        const Success(
          CompassSensorData(heading: 42.0, tilt: 7.0, isLowAccuracy: true),
        ),
      );
      await sensorNext;

      repository.enqueueQibla(
        _qibla(direction: 200.0, phoneHeading: 0.0, tilt: 0.0),
      );
      final locationNext = cubit.stream.firstWhere(
        (state) => state is QiblaCompass && state.entity.direction == 200.0,
      );
      repository.locationController.add(
        const Success(QiblaLocation(latitude: 31.0, longitude: 32.0)),
      );
      final updated = (await locationNext) as QiblaCompass;

      expect(updated.entity.direction, 200.0);
      expect(updated.entity.phoneHeading, 42.0);
      expect(updated.entity.tilt, 7.0);
      expect(updated.entity.isLowAccuracy, isTrue);
      expect(repository.calculateCalls, 2);
    });

    test('compass stream failure is not logged again', () async {
      await cubit.startTracking();
      expect(cubit.state, isA<QiblaCompass>());

      repository.compassController.add(
        const FailureResult(SensorFailure(message: 'already logged')),
      );
      await _flushMicrotasks();

      expect(logger.errorCount, 0);
      expect(cubit.state, isA<QiblaCompass>());
    });

    test('raw compass stream error is logged', () async {
      await cubit.startTracking();

      repository.compassController.addError(StateError('raw failure'));
      await _flushMicrotasks();

      expect(logger.errorCount, 1);
    });

    test('raw location stream error is logged', () async {
      await cubit.startTracking();
      final calculateCalls = repository.calculateCalls;

      repository.locationController.addError(StateError('raw failure'));
      await _flushMicrotasks();

      expect(logger.errorCount, 1);
      expect(repository.calculateCalls, calculateCalls);
    });

    test('location stream failure is not logged again', () async {
      await cubit.startTracking();
      final calculateCalls = repository.calculateCalls;

      repository.locationController.add(
        const FailureResult(LocationFailure(message: 'already logged')),
      );
      await _flushMicrotasks();

      expect(logger.errorCount, 0);
      expect(repository.calculateCalls, calculateCalls);
    });

    test('overlapping location events run one calculation at a time', () async {
      await cubit.startTracking();
      final gate = Completer<void>();
      final calculationStarted = Completer<void>();
      repository.calculationGate = gate;
      repository.calculationStarted = calculationStarted;
      repository.enqueueQibla(_qibla(direction: 200.0));
      repository.enqueueQibla(_qibla(direction: 300.0));

      repository.locationController.add(
        const Success(QiblaLocation(latitude: 31.0, longitude: 32.0)),
      );
      await calculationStarted.future;
      // Arrives while the first recalculation is still running: dropped.
      repository.locationController.add(
        const Success(QiblaLocation(latitude: 31.0, longitude: 32.0)),
      );
      await _flushMicrotasks();

      expect(repository.calculateCalls, 2);

      gate.complete();
      await cubit.stream.firstWhere(
        (state) => state is QiblaCompass && state.entity.direction == 200.0,
      );
      await _flushMicrotasks();

      // The guard is released: the next event recalculates again.
      repository.locationController.add(
        const Success(QiblaLocation(latitude: 31.0, longitude: 32.0)),
      );
      await cubit.stream.firstWhere(
        (state) => state is QiblaCompass && state.entity.direction == 300.0,
      );

      expect(repository.calculateCalls, 3);
    });

    test('recheckOnResume skips pending states', () async {
      for (final state in <QiblaState>[
        const QiblaInitial(),
        const QiblaPermission(),
        const QiblaLoading(),
        const QiblaUnsupported('unsupported'),
      ]) {
        cubit.setTestState(state);
        await cubit.recheckOnResume();
        expect(repository.checkPermissionCalls, 0);
      }
    });

    test(
      'recheckOnResume starts tracking when permission is granted',
      () async {
        cubit.setTestState(
          const QiblaDenied(AppStrings.locationPermissionDeniedTitle),
        );
        repository.permissionStatus = LocationPermissionStatus.granted;

        await cubit.recheckOnResume();

        expect(cubit.state, isA<QiblaCompass>());
        expect(repository.checkPermissionCalls, 1);
      },
    );

    test('recheckOnResume emits denied when permission was revoked', () async {
      cubit.setTestState(_compassState());
      repository.permissionStatus = LocationPermissionStatus.denied;

      await cubit.recheckOnResume();

      expect(cubit.state, isA<QiblaDenied>());
      expect(
        (cubit.state as QiblaDenied).message,
        AppStrings.locationPermissionDeniedTitle,
      );
    });

    test('recheckOnResume does not re-emit an existing denied state', () async {
      cubit.setTestState(const QiblaDenied('already denied'));
      repository.permissionStatus = LocationPermissionStatus.denied;
      var emissions = 0;
      final subscription = cubit.stream.listen((_) => emissions++);

      await cubit.recheckOnResume();
      await subscription.cancel();

      expect(emissions, 0);
      expect((cubit.state as QiblaDenied).message, 'already denied');
    });

    test('resumed lifecycle triggers recheckOnResume', () async {
      cubit.setTestState(_compassState());
      repository.permissionStatus = LocationPermissionStatus.denied;
      final denied = cubit.stream.firstWhere((state) => state is QiblaDenied);

      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
      await _flushMicrotasks();
      expect(cubit.state, isA<QiblaCompass>());

      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await denied;

      expect(cubit.state, isA<QiblaDenied>());
    });

    test('pausing or hiding stops sensor subscriptions', () async {
      for (final lifecycle in <AppLifecycleState>[
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
      ]) {
        await cubit.startTracking();
        expect(repository.compassController.hasListener, isTrue);
        expect(repository.locationController.hasListener, isTrue);

        cubit.didChangeAppLifecycleState(lifecycle);
        await _flushMicrotasks();

        expect(
          repository.compassController.hasListener,
          isFalse,
          reason: '$lifecycle must stop the compass subscription',
        );
        expect(
          repository.locationController.hasListener,
          isFalse,
          reason: '$lifecycle must stop the location subscription',
        );
      }
    });

    test('resuming after pause restarts tracking through recheck', () async {
      await cubit.startTracking();
      cubit.didChangeAppLifecycleState(AppLifecycleState.paused);
      await _flushMicrotasks();
      expect(repository.compassController.hasListener, isFalse);

      final restarted = cubit.stream.firstWhere(
        (state) => state is QiblaCompass,
      );
      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await restarted;
      await _flushMicrotasks();

      expect(repository.checkPermissionCalls, 1);
      expect(repository.compassController.hasListener, isTrue);
      expect(repository.locationController.hasListener, isTrue);
    });

    test('settings methods delegate without changing state', () async {
      var emissions = 0;
      final subscription = cubit.stream.listen((_) => emissions++);

      await cubit.openAppSettings();
      await cubit.openLocationSettings();
      await subscription.cancel();

      expect(repository.openAppSettingsCalls, 1);
      expect(repository.openLocationSettingsCalls, 1);
      expect(emissions, 0);
      expect(cubit.state, isA<QiblaInitial>());
    });

    test('close cancels active sensor subscriptions', () async {
      await cubit.startTracking();
      expect(repository.compassController.hasListener, isTrue);
      expect(repository.locationController.hasListener, isTrue);

      await cubit.close();

      expect(repository.compassController.hasListener, isFalse);
      expect(repository.locationController.hasListener, isFalse);
    });

    test('close stops emissions and delegation', () async {
      await cubit.close();
      expect(cubit.isClosed, isTrue);

      await cubit.initialize();
      await cubit.recheckOnResume();
      await cubit.requestPermission();
      await cubit.startTracking();
      await cubit.openAppSettings();
      await cubit.openLocationSettings();
      cubit.didChangeAppLifecycleState(AppLifecycleState.resumed);
      repository.compassController.add(
        const Success(CompassSensorData(heading: 90.0, tilt: 0.0)),
      );
      await _flushMicrotasks();

      expect(cubit.state, isA<QiblaInitial>());
      expect(repository.hasSensorCalls, 0);
      expect(repository.checkPermissionCalls, 0);
      expect(repository.requestPermissionCalls, 0);
      expect(repository.calculateCalls, 0);
      expect(repository.openAppSettingsCalls, 0);
      expect(repository.openLocationSettingsCalls, 0);
    });
  });
}

QiblaEntity _qibla({
  double direction = 135.0,
  double phoneHeading = 10.0,
  double tilt = 1.0,
  bool isLowAccuracy = false,
}) => QiblaEntity(
  direction: direction,
  distanceKm: 1200.0,
  location: const QiblaLocation(latitude: 30.0, longitude: 31.0),
  phoneHeading: phoneHeading,
  tilt: tilt,
  isLowAccuracy: isLowAccuracy,
);

QiblaCompass _compassState() => QiblaCompass(entity: _qibla());

class _TestableQiblaCubit extends QiblaCubit {
  _TestableQiblaCubit({
    required super.checkCompassSensor,
    required super.checkLocationPermission,
    required super.requestLocationPermission,
    required super.calculateQiblaDirection,
    required super.getCompassStream,
    required super.getLocationStream,
    required super.openAppSettings,
    required super.openLocationSettings,
    super.logger,
  });

  void setTestState(QiblaState state) => emit(state);
}

class _FakeRepository implements QiblaRepository {
  bool hasSensor = true;
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  Failure? sensorFailure;
  Failure? permissionFailure;
  Failure? requestFailure;
  Failure? calculationFailure;
  Completer<void>? calculationGate;
  Completer<void>? calculationStarted;

  final List<QiblaEntity> _qiblaQueue = <QiblaEntity>[];
  QiblaEntity? _lastQibla;
  final StreamController<Result<CompassSensorData>> compassController =
      StreamController<Result<CompassSensorData>>.broadcast();
  final StreamController<Result<QiblaLocation>> locationController =
      StreamController<Result<QiblaLocation>>.broadcast();

  int hasSensorCalls = 0;
  int checkPermissionCalls = 0;
  int requestPermissionCalls = 0;
  int calculateCalls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  void enqueueQibla(QiblaEntity qibla) => _qiblaQueue.add(qibla);

  Future<void> dispose() async {
    await compassController.close();
    await locationController.close();
  }

  @override
  Future<Result<bool>> hasCompassSensor() async {
    hasSensorCalls++;
    if (sensorFailure != null) return FailureResult(sensorFailure!);
    return Success(hasSensor);
  }

  @override
  Future<Result<LocationPermissionStatus>> checkLocationPermission() async {
    checkPermissionCalls++;
    if (permissionFailure != null) return FailureResult(permissionFailure!);
    return Success(permissionStatus);
  }

  @override
  Future<Result<LocationPermissionStatus>> requestLocationPermission() async {
    requestPermissionCalls++;
    if (requestFailure != null) return FailureResult(requestFailure!);
    return Success(permissionStatus);
  }

  @override
  Future<Result<QiblaEntity>> calculateQiblaDirection() async {
    calculateCalls++;
    if (calculationStarted != null && !calculationStarted!.isCompleted) {
      calculationStarted!.complete();
    }
    if (calculationGate != null) await calculationGate!.future;
    if (calculationFailure != null) return FailureResult(calculationFailure!);
    if (_qiblaQueue.isNotEmpty) _lastQibla = _qiblaQueue.removeAt(0);
    if (_lastQibla == null) {
      return const FailureResult(CacheFailure(message: 'no data'));
    }
    return Success(_lastQibla!);
  }

  @override
  Stream<Result<CompassSensorData>> getCompassStream() =>
      compassController.stream;

  @override
  Stream<Result<QiblaLocation>> getLocationStream() =>
      locationController.stream;

  @override
  Future<Result<void>> openAppSettings() async {
    openAppSettingsCalls++;
    return const Success(null);
  }

  @override
  Future<Result<void>> openLocationSettings() async {
    openLocationSettingsCalls++;
    return const Success(null);
  }
}
