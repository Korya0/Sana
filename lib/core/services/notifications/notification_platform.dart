import 'package:sana/core/services/notifications/app_notification.dart';

abstract interface class NotificationPlatform {
  // Initialize
  Future<void> initialize();

  // Notification permission status
  Future<bool> hasNotificationPermission();

  // Notification permission
  Future<bool> requestNotificationPermission();

  // Exact alarm permission
  Future<bool> canScheduleExactNotifications();

  // Requests exact alarm permission
  Future<void> requestExactAlarmsPermission();

  // Zoned schedule
  Future<void> zonedSchedule(
    AppNotification notification,
    DateTime scheduled,
    bool exact,
  );

  // Notification settings
  Future<void> openNotificationSettings();

  // Cancel
  Future<void> cancel(String id);
}
