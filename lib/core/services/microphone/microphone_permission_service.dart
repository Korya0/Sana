import 'package:sana/core/error/result.dart';

enum MicrophonePermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
}

abstract interface class MicrophonePermissionService {
  Future<Result<MicrophonePermissionStatus>> checkPermission();

  Future<Result<MicrophonePermissionStatus>> requestPermission();

  Future<Result<void>> openAppSettings();
}
