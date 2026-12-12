import 'dart:async';

import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_fix.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/utils/app_logger.dart';

class LocationServiceImpl implements LocationService {
  const LocationServiceImpl({
    required this.logger,
    required this.platform,
  });

  final AppLogger logger;
  final LocationPlatform platform;

  static const int _maxWatchReconnectAttempts = 3;
  static const List<Duration> _watchReconnectDelays = <Duration>[
    AppDurations.ms500,
    AppDurations.ms800,
    AppDurations.ms1400,
  ];

  // Permission status
  @override
  Future<Result<LocationPermissionStatus>> checkPermission() async {
    try {
      return Result.success(await platform.hasPermission());
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.locationPermissionDeniedTitle),
      );
    }
  }

  // Requests permission
  @override
  Future<Result<LocationPermissionStatus>> requestPermission() async {
    try {
      return Result.success(await platform.requestPermission());
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.locationPermissionDeniedTitle),
      );
    }
  }

  // Current location
  @override
  Future<Result<LocationFix>> getCurrentLocation() async {
    try {
      final permission = await platform.hasPermission();
      if (permission != LocationPermissionStatus.granted) {
        return const Result.failure(
          PermissionFailure(message: AppStrings.locationPermissionDeniedTitle),
        );
      }
      return Result.success(await platform.getCurrentPosition());
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: getCurrentLocation failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        LocationFailure(message: AppStrings.locationUnavailableTitle),
      );
    }
  }

  // Location stream
  @override
  Stream<LocationFix> watchLocation() async* {
    var reconnects = 0;
    while (true) {
      var converted = false;
      try {
        await for (final fix in platform.watchPosition().handleError((
          Object error,
          StackTrace stackTrace,
        ) {
          if (error is Failure) throw error;
          logger.error(
            'LocationService: watchLocation failed',
            error: error,
            stackTrace: stackTrace,
            report: false,
          );
          converted = true;
          throw const LocationFailure(
            message: AppStrings.locationUnavailableTitle,
          );
        })) {
          yield fix;
        }
        return;
      } on Failure {
        // Failures from below are terminal; only transient errors converted
        // above are retried, and only up to the reconnect cap.
        if (!converted || reconnects >= _maxWatchReconnectAttempts) {
          rethrow;
        }
        await Future<void>.delayed(_watchReconnectDelays[reconnects]);
        reconnects++;
      } catch (error, stackTrace) {
        logger.error(
          'LocationService: watchLocation failed',
          error: error,
          stackTrace: stackTrace,
          report: false,
        );
        if (reconnects >= _maxWatchReconnectAttempts) {
          throw const LocationFailure(
            message: AppStrings.locationUnavailableTitle,
          );
        }
        await Future<void>.delayed(_watchReconnectDelays[reconnects]);
        reconnects++;
      }
    }
  }

  // App settings
  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await platform.openAppSettings();
      if (!opened) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.locationSettingsError),
        );
      }
      return const Result.success(null);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.locationSettingsError),
      );
    }
  }

  // Location settings
  @override
  Future<Result<void>> openLocationSettings() async {
    try {
      final opened = await platform.openLocationSettings();
      if (!opened) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.locationSettingsError),
        );
      }
      return const Result.success(null);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationService: openLocationSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.locationSettingsError),
      );
    }
  }
}
