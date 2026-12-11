import 'dart:async';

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

  // Permission status
  @override
  Future<Result<bool>> checkPermission() async {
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
  Future<Result<bool>> requestPermission() async {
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
  Stream<LocationFix> watchLocation() => platform.watchPosition().transform(
    StreamTransformer<LocationFix, LocationFix>.fromHandlers(
      handleData: (fix, sink) => sink.add(fix),
      handleError: (error, stackTrace, sink) {
        if (error is Failure) {
          sink.addError(error, stackTrace);
          return;
        }
        logger.error(
          'LocationService: watchLocation failed',
          error: error,
          stackTrace: stackTrace,
          report: false,
        );
        sink.addError(
          const LocationFailure(
            message: AppStrings.locationUnavailableTitle,
          ),
          stackTrace,
        );
      },
    ),
  );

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
        GeneralFailure(message: AppStrings.locationPermissionDeniedTitle),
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
        GeneralFailure(message: AppStrings.locationUnavailableTitle),
      );
    }
  }
}
