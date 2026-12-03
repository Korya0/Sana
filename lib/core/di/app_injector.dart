import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/app_cubit/theme/theme_cubit.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/services/app_icon/default_app_icon_service.dart';
import 'package:sana/core/services/app_icon/method_channel_app_icon_platform.dart';
import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_local_storage.dart';
import 'package:sana/core/services/location/default_location_service.dart';
import 'package:sana/core/services/location/geolocator_location_platform.dart';
import 'package:sana/core/services/location/location_service.dart';
import 'package:sana/core/services/microphone/microphone_permission_service.dart';
import 'package:sana/core/services/microphone/permission_handler_microphone_permission_service.dart';
import 'package:sana/core/services/notifications/key_value_notification_store.dart';
import 'package:sana/core/services/notifications/local_notification_platform.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/core/services/notifications/notification_store.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service_impl.dart';
import 'package:sana/core/utils/app_logger.dart';

final GetIt sl = GetIt.instance;

Future<void> setupCoreDependencies(GetIt sl) async {
  final localStorage = await AppLocalStorage.open();

  // Logging
  sl.registerLazySingleton<AppLogger>(() => const AppLogger());

  // Storage
  sl.registerSingleton<AppLocalStorage>(localStorage);
  sl.registerSingleton<AppKeyValueStore>(localStorage);

  // Notifications
  sl
    ..registerLazySingleton<NotificationPlatform>(
      () => LocalNotificationPlatform(FlutterLocalNotificationsPlugin()),
    )
    ..registerLazySingleton<NotificationStore>(
      () => KeyValueNotificationStore(sl<AppKeyValueStore>()),
    )
    ..registerLazySingleton<NotificationService>(
      () => NotificationService(
        platform: sl<NotificationPlatform>(),
        store: sl<NotificationStore>(),
        logger: sl<AppLogger>(),
      ),
    );

  // Location
  sl.registerLazySingleton<LocationService>(
    () => DefaultLocationService(
      logger: sl<AppLogger>(),
      platform: const GeolocatorLocationPlatform(),
    ),
  );

  // Microphone permission
  sl.registerLazySingleton<MicrophonePermissionService>(
    () => PermissionHandlerMicrophonePermissionService(sl<AppLogger>()),
  );

  // Volume buttons
  sl.registerLazySingleton<VolumeButtonsService>(
    () => DefaultVolumeButtonsService(sl<AppLogger>()),
  );

  // App icon
  sl
    ..registerLazySingleton<AppIconPlatform>(MethodChannelAppIconPlatform.new)
    ..registerLazySingleton<AppIconService>(
      () => DefaultAppIconService(
        platform: sl<AppIconPlatform>(),
        logger: sl<AppLogger>(),
      ),
    );

  // Cubits
  sl.registerLazySingleton<ThemeCubit>(
    () => ThemeCubit(sl<AppLocalStorage>())..loadSavedTheme(),
  );
}
