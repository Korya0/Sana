import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/di/features/azkar_di.dart';
import 'package:sana/core/di/features/maktaba_di.dart';
import 'package:sana/core/di/features/qibla_di.dart';
import 'package:sana/core/di/features/quran_di.dart';
import 'package:sana/core/di/features/salawat_repeat_di.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/app_icon_service_impl.dart';
import 'package:sana/core/services/app_icon/method_channel_app_icon_platform.dart';
import 'package:sana/core/services/clipboard/clipboard_service.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/hive_key_value_store.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';
import 'package:sana/core/services/location/location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/location/location_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service_impl.dart';
import 'package:sana/core/services/microphone/microphone_platform.dart';
import 'package:sana/core/services/microphone/permission_handler_microphone_platform.dart';
import 'package:sana/core/services/notifications/key_value_notification_store.dart';
import 'package:sana/core/services/notifications/local_notification_platform.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/services/notifications/permission_handler_battery_optimization_platform.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service_impl.dart';
import 'package:sana/core/utils/app_logger.dart';

final GetIt sl = GetIt.instance;

Future<void> setupCoreDependencies(GetIt sl) async {
  final localStorage = await HiveKeyValueStore.open();

  // Logging
  sl.registerLazySingleton<AppLogger>(() => const AppLogger());

  // Storage
  sl.registerSingleton<HiveKeyValueStore>(localStorage);
  sl.registerSingleton<AppKeyValueStore>(localStorage);

  // Notifications
  sl
    ..registerLazySingleton<NotificationNavigation>(
      () => NotificationNavigation(),
    )
    ..registerLazySingleton<NotificationPlatform>(
      () => LocalNotificationPlatform(
        FlutterLocalNotificationsPlugin(),
        navigation: sl<NotificationNavigation>(),
      ),
    )
    ..registerLazySingleton<NotificationStore>(
      () => KeyValueNotificationStore(
        sl<AppKeyValueStore>(),
        sl<AppLogger>(),
      ),
    )
    ..registerLazySingleton<NotificationService>(
      () => NotificationService(
        platform: sl<NotificationPlatform>(),
        store: sl<NotificationStore>(),
        logger: sl<AppLogger>(),
        batteryOptimization:
            const PermissionHandlerBatteryOptimizationPlatform(),
      ),
    );

  // Location
  sl
    ..registerLazySingleton<LocationPlatform>(GeolocatorLocationPlatform.new)
    ..registerLazySingleton<LocationService>(
      () => LocationServiceImpl(
        logger: sl<AppLogger>(),
        platform: sl<LocationPlatform>(),
      ),
    );

  // Microphone permission
  sl
    ..registerLazySingleton<MicrophonePlatform>(
      PermissionHandlerMicrophonePlatform.new,
    )
    ..registerLazySingleton<MicrophonePermissionService>(
      () => MicrophonePermissionServiceImpl(
        logger: sl<AppLogger>(),
        platform: sl<MicrophonePlatform>(),
      ),
    );

  // Volume buttons
  sl.registerLazySingleton<VolumeButtonsService>(
    () => VolumeButtonsServiceImpl(sl<AppLogger>()),
  );

  // App icon
  sl
    ..registerLazySingleton<AppIconPlatform>(MethodChannelAppIconPlatform.new)
    ..registerLazySingleton<AppIconService>(
      () => AppIconServiceImpl(
        platform: sl<AppIconPlatform>(),
        logger: sl<AppLogger>(),
      ),
    );

  // Clipboard
  sl.registerLazySingleton<ClipboardService>(
    () => ClipboardService(logger: sl<AppLogger>()),
  );

  // Routing
  sl.registerLazySingleton<AppRouteObserver>(() => AppRouteObserver());

  // Cubits
  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(sl<AppKeyValueStore>())..loadSavedTheme(),
  );

  // Features
  setupAzkarDependencies(sl);
  setupMaktabaDependencies(sl);
  setupQiblaDependencies(sl);
  setupQuranDependencies(sl);
  setupSalawatRepeatDependencies(sl);
}
