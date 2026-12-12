import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/notifications/permission_handler_battery_optimization_platform.dart';

void main() {
  group('PermissionHandlerBatteryOptimizationPlatform', () {
    setUp(() {
      // The test binding pretends to be Android by default.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    });

    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });

    test(
      'non-Android hosts report the app as exempt with nothing to request',
      () async {
        const platform = PermissionHandlerBatteryOptimizationPlatform();

        expect(await platform.isIgnoringBatteryOptimizations(), isTrue);
        expect(await platform.requestIgnoreBatteryOptimizations(), isTrue);
      },
    );
  });
}
