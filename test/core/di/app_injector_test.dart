import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_cubit.dart';
import 'package:sana/features/quran/presentation/cubits/quran/quran_cubit.dart';
import 'package:sana/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late GetIt container;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('sana_di_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => tempDir.path,
        );
  });

  tearDownAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    await Hive.close();
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } on FileSystemException {
      // Windows may still hold the box file briefly; harmless leftover.
    }
  });

  group('AppInjector', () {
    setUp(() {
      container = GetIt.asNewInstance();
    });

    tearDown(() async {
      await container.reset();
    });

    test('setupCoreDependencies registers the core services', () async {
      await setupCoreDependencies(container);

      expect(container.isRegistered<AppLogger>(), isTrue);
      expect(container.isRegistered<AppKeyValueStore>(), isTrue);
      expect(container.isRegistered<HiveKeyValueStore>(), isTrue);
      expect(container.isRegistered<NotificationNavigation>(), isTrue);
      expect(container.isRegistered<NotificationPlatform>(), isTrue);
      expect(container.isRegistered<NotificationStore>(), isTrue);
      expect(container.isRegistered<NotificationService>(), isTrue);
      expect(container.isRegistered<LocationService>(), isTrue);
      expect(container.isRegistered<MicrophonePermissionService>(), isTrue);
      expect(container.isRegistered<VolumeButtonsService>(), isTrue);
      expect(container.isRegistered<AppIconService>(), isTrue);
      expect(container.isRegistered<AppRouteObserver>(), isTrue);
      expect(container.isRegistered<ThemeCubit>(), isTrue);
    });

    test('setupCoreDependencies registers the feature cubits', () async {
      await setupCoreDependencies(container);

      expect(container.isRegistered<TasbeehCubit>(), isTrue);
      expect(container.isRegistered<QiblaCubit>(), isTrue);
      expect(container.isRegistered<QuranCubit>(), isTrue);
      expect(container.isRegistered<SalawatRepeatCubit>(), isTrue);
    });

    test('core singletons resolve and the store round-trips', () async {
      await setupCoreDependencies(container);

      expect(container<AppLogger>(), isA<AppLogger>());
      expect(
        container<NotificationNavigation>(),
        isA<NotificationNavigation>(),
      );
      expect(container<ThemeCubit>(), isA<ThemeCubit>());

      final store = container<AppKeyValueStore>();
      await store.write<String>('di_test_key', 'di_test_value');
      expect(store.read<String>('di_test_key'), 'di_test_value');
    });
  });
}
