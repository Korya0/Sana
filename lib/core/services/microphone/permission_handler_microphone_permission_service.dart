import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/utils/app_logger.dart';

class PermissionHandlerMicrophonePermissionService
    implements MicrophonePermissionService {
  const PermissionHandlerMicrophonePermissionService(this._logger);

  final AppLogger _logger;

  @override
  Future<Result<MicrophonePermissionStatus>> checkPermission() async {
    try {
      return Result.success(_mapStatus(await ph.Permission.microphone.status));
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MicrophonePermissionService: checkPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        UnknownFailure(message: AppStrings.microphonePermissionError),
      );
    }
  }

  @override
  Future<Result<MicrophonePermissionStatus>> requestPermission() async {
    try {
      return Result.success(
        _mapStatus(await ph.Permission.microphone.request()),
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MicrophonePermissionService: requestPermission failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        UnknownFailure(message: AppStrings.microphonePermissionError),
      );
    }
  }

  @override
  Future<Result<void>> openAppSettings() async {
    try {
      final opened = await ph.openAppSettings();
      if (opened) return const Result.success(null);
      return const Result.failure(
        PermissionFailure(message: AppStrings.microphoneSettingsError),
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MicrophonePermissionService: openAppSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        PermissionFailure(message: AppStrings.microphoneSettingsError),
      );
    }
  }

  MicrophonePermissionStatus _mapStatus(ph.PermissionStatus status) {
    if (status.isGranted) return MicrophonePermissionStatus.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return MicrophonePermissionStatus.permanentlyDenied;
    }
    return MicrophonePermissionStatus.denied;
  }
}
