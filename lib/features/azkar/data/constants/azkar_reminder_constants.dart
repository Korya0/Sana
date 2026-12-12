abstract final class AzkarReminderConstants {
  static const String owner = 'azkar';
  static const String notificationIdPrefix = 'azkar_';
  static const int schemaVersion = 1;

  // Persisted JSON keys (snake_case).
  static const String keyCategoryId = 'category_id';
  static const String keyCategoryName = 'category_name';
  static const String keyNotificationId = 'notification_id';
  static const String keyHour = 'hour';
  static const String keyMinute = 'minute';
  static const String keyWeekdays = 'weekdays';

  // Legacy camelCase keys, read-only fallback for already-stored reminders.
  static const String legacyKeyCategoryId = 'categoryId';
  static const String legacyKeyCategoryName = 'categoryName';
  static const String legacyKeyNotificationId = 'notificationId';
}
