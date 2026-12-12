import 'package:permission_handler/permission_handler.dart' as ph;

abstract interface class MicrophonePlatform {
  // Permission status
  Future<ph.PermissionStatus> status();

  // Requests permission
  Future<ph.PermissionStatus> request();

  // App settings
  Future<bool> openAppSettings();
}
