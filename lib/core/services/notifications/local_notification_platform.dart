import 'dart:ui' show Brightness, Color, PlatformDispatcher;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/services/notifications/app_notification.dart'
    show AppNotification, resolveNotificationPlatformId;
import 'package:sana/core/services/notifications/notification_constants.dart';
import 'package:sana/core/services/notifications/notification_navigation.dart';
import 'package:sana/core/services/notifications/notification_platform.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationPlatform implements NotificationPlatform {
  LocalNotificationPlatform(
    this._plugin, {
    required NotificationNavigation navigation,
    Brightness Function()? deviceBrightness,
  }) : _navigation = navigation,
       _deviceBrightness =
           deviceBrightness ??
           (() => PlatformDispatcher.instance.platformBrightness);

  final FlutterLocalNotificationsPlugin _plugin;
  final NotificationNavigation _navigation;
  final Brightness Function() _deviceBrightness;
  bool _timeZonesInitialized = false;

  // Initialize
  @override
  Future<void> initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(NotificationConstants.smallIcon),
      ),
      onDidReceiveNotificationResponse: (response) =>
          _navigation.handle(response.payload),
    );

    // A tap that launched a terminated app is not delivered to the callback.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _navigation.handle(
        launchDetails?.notificationResponse?.payload,
        navigate: false,
      );
    }
  }

  // Notification permission status
  @override
  Future<bool> hasNotificationPermission() async =>
      (await ph.Permission.notification.status).isGranted;

  // Notification permission
  @override
  Future<bool> requestNotificationPermission() async =>
      (await ph.Permission.notification.request()).isGranted;

  // Exact alarm permission
  @override
  Future<bool> canScheduleExactNotifications() async =>
      await _android?.canScheduleExactNotifications() ?? false;

  // Requests exact alarm permission
  @override
  Future<void> requestExactAlarmsPermission() async =>
      await _android?.requestExactAlarmsPermission();

  // Zoned schedule
  @override
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduledAt,
    bool exact,
  ) async {
    _ensureTimeZonesInitialized();
    final timezone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(timezone.identifier);
    await _plugin.zonedSchedule(
      id: notification.platformId,
      title: notification.title,
      body: notification.body,
      scheduledDate: tz.TZDateTime.from(scheduledAt, location),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationConstants.channelId,
          AppStrings.notificationChannelName,
          channelDescription: AppStrings.notificationChannelDescription,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          color: _accent,
          largeIcon: const DrawableResourceAndroidBitmap(
            NotificationConstants.largeIcon,
          ),
        ),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: _repeatFor(notification),
      payload: notification.payload ?? notification.owner,
    );
  }

  // Lazily loads the IANA database on first scheduling use, off startup
  void _ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) return;
    tzdata.initializeTimeZones();
    _timeZonesInitialized = true;
  }

  // Repeats daily for a full week and weekly for one weekday; otherwise one-shot
  DateTimeComponents? _repeatFor(AppNotification notification) {
    if (notification.weekdays.length == DateTime.daysPerWeek) {
      return DateTimeComponents.time;
    }
    if (notification.weekdays.length == 1) {
      return DateTimeComponents.dayOfWeekAndTime;
    }
    return null;
  }

  // Notification settings
  @override
  Future<void> openNotificationSettings() => ph.openAppSettings();

  // Cancel
  @override
  Future<void> cancel(String id) =>
      _plugin.cancel(id: resolveNotificationPlatformId(id));

  // Accent by device theme
  Color get _accent => AppColorsCommon.notificationAccent(_deviceBrightness());

  // Android plugin (null on platforms without it)
  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
}
