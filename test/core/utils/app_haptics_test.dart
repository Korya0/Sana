import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/app_haptics.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppHaptics.lightImpact', () {
    test('invokes a vibration on the platform channel', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            calls.add(call);
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await AppHaptics.lightImpact();

      expect(calls, hasLength(1));
      expect(calls.single.method, 'HapticFeedback.vibrate');
      expect(calls.single.arguments, isNull);
    });
  });

  group('AppHaptics.doubleTapImpact', () {
    // A plain test (not testWidgets): the platform-channel round trip
    // cannot complete inside the widget test's fake-async zone.
    test('vibrates, waits, then vibrates a second time', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            calls.add(call);
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      // Returns after the first tap; the second lands after the gap. (The
      // intermediate count is not asserted: the test zone elapses the
      // pending timer while awaiting, so both taps may already be in.)
      await AppHaptics.doubleTapImpact();

      await Future<void>.delayed(
        AppDurations.ms200 + const Duration(milliseconds: 50),
      );

      expect(calls, hasLength(2));
      expect(
        calls.map((call) => call.method),
        everyElement('HapticFeedback.vibrate'),
      );
    });
  });
}
