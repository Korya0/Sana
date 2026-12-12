import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/services/microphone/microphone_platform.dart';

class PermissionHandlerMicrophonePlatform implements MicrophonePlatform {
  const PermissionHandlerMicrophonePlatform();

  // Permission status
  @override
  Future<ph.PermissionStatus> status() => ph.Permission.microphone.status;

  // Requests permission
  @override
  Future<ph.PermissionStatus> request() => ph.Permission.microphone.request();

  // App settings
  @override
  Future<bool> openAppSettings() => ph.openAppSettings();
}
