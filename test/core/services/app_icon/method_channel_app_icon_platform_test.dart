import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/app_icon/app_icon_constants.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/method_channel_app_icon_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(AppIconServiceConstants.channelName);
  final calls = <MethodCall>[];

  group('MethodChannelAppIconPlatform', () {
    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return null;
          });
    });

    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('reports Android as supported and iOS as unsupported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(MethodChannelAppIconPlatform().isSupported, isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(MethodChannelAppIconPlatform().isSupported, isFalse);
    });

    test('sends the light variant on the app icon channel', () async {
      await MethodChannelAppIconPlatform().setVariant(AppIconVariant.light);

      expect(calls, hasLength(1));
      expect(calls.single.method, AppIconServiceConstants.methodSetVariant);
      expect(calls.single.arguments, 'light');
    });

    test('sends the dark variant on the app icon channel', () async {
      await MethodChannelAppIconPlatform().setVariant(AppIconVariant.dark);

      expect(calls, hasLength(1));
      expect(calls.single.arguments, 'dark');
    });

    test('passes the native error up as a platform exception', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            throw PlatformException(code: 'switch_failed');
          });

      await expectLater(
        MethodChannelAppIconPlatform().setVariant(AppIconVariant.dark),
        throwsA(isA<PlatformException>()),
      );
    });
  });
}
