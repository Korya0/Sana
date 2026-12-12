import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/app_initializer.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/utils/app_bloc_observer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('sana_initializer_test_');

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    // path_provider: Hive.initFlutter resolves the documents directory here.
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tempDir.path,
    );

    // SystemChrome (edge-to-edge, portrait lock).
    messenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => null,
    );

    // flutter_timezone: LocalNotificationPlatform resolves the zone name.
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      (call) async => 'Africa/Cairo',
    );

    // flutter_local_notifications: initialize + launch details.
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async => switch (call.method) {
        'initialize' => true,
        'getNotificationAppLaunchDetails' => <String, Object?>{
          'notificationLaunchedApp': false,
          'notificationResponse': null,
        },
        _ => null,
      },
    );
  });

  tearDownAll(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_timezone'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      null,
    );
    await Hive.close();
    // Best effort: Windows may still hold the box file briefly after
    // close; the OS reclaims the temp directory on its own schedule.
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Leftover temp files are harmless.
    }
  });

  group('AppInitializer', () {
    tearDown(() async {
      await sl.reset();
    });

    test('initialize wires DI, the bloc observer and services', () async {
      await AppInitializer.initialize();

      expect(Bloc.observer, isA<AppBlocObserver>());
      expect(sl.isRegistered<ThemeCubit>(), isTrue);
      expect(sl.isRegistered<NotificationNavigation>(), isTrue);
      expect(sl.isRegistered<NotificationService>(), isTrue);
    });
  });
}
