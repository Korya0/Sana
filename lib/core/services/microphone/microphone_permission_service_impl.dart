import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/utils/app_logger.dart';

class MicrophonePermissionServiceImpl implements MicrophonePermissionService {
  const MicrophonePermissionServiceImpl({
    required this.logger,
    required this.platform,
  });

  final AppLogger logger;
  final MicrophonePlatform platform;

  // Permission status
  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async {
    try {
      return Result.success(_mapStatus(await platform.status()));
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.microphonePermissionError),
      );
    }
  }

  // Requests permission
  @override
  Future<Result<MicrophonePermissionStatus>> requestPermission() async {
    try {
      return Result.success(_mapStatus(await platform.request()));
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.microphonePermissionError),
      );
    }
  }

  // App settings
  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await platform.openAppSettings();
      if (!opened) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.microphoneSettingsError),
        );
      }
      return const Result.success(null);
    } on Failure catch (failure) {
      return Result.failure(failure);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MicrophonePermissionService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        GeneralFailure(message: AppStrings.microphoneSettingsError),
      );
    }
  }

  MicrophonePermissionStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted) return MicrophonePermissionStatus.granted;
    if (status.isRestricted) return MicrophonePermissionStatus.restricted;
    if (status.isPermanentlyDenied) {
      return MicrophonePermissionStatus.permanentlyDenied;
    }
    return MicrophonePermissionStatus.denied;
  }
}
