import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_fix.dart';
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
        'LocationServiceImpl: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.qiblaDeniedTitle),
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
        'LocationServiceImpl: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.qiblaDeniedTitle),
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
        'LocationServiceImpl: getCurrentLocation failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        LocationFailure(message: AppStrings.qiblaFailedTitle),
      );
    }
  }

  // Location stream
  @override
  Stream<LocationFix> watchLocation() => platform.watchPosition();

  // App settings
  @override
  Future<Result<void>> openAppSettings() async {
    try {
      await platform.openAppSettings();
      return const Result.success(null);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationServiceImpl: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.qiblaDeniedTitle),
      );
    }
  }

  // Location settings
  @override
  Future<Result<void>> openLocationSettings() async {
    try {
      await platform.openLocationSettings();
      return const Result.success(null);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'LocationServiceImpl: openLocationSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.qiblaFailedTitle),
      );
    }
  }
}
