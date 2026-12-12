import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/platform_support.dart';
import 'package:sana/core/services/notifications/battery_optimization_platform.dart';

class PermissionHandlerBatteryOptimizationPlatform
    implements BatteryOptimizationPlatform {
  const PermissionHandlerBatteryOptimizationPlatform();

  // Android-only: other platforms have nothing to guide
  bool get _isAndroid => PlatformSupport.isAndroid;

  // Exemption status
  @override
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (!_isAndroid) return true;
    return (await ph.Permission.ignoreBatteryOptimizations.status).isGranted;
  }

  // Requests the exemption
  @override
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (!_isAndroid) return true;
    return (await ph.Permission.ignoreBatteryOptimizations.request()).isGranted;
  }
}
