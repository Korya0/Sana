abstract final class NotificationConstants {
  NotificationConstants._();

  static const String channelId = 'azkar_reminders';
  static const String storageKey = 'active_notifications';
  static const String unreadableStorageKey = 'active_notifications_unreadable';
  static const String storageVersionKey = 'version';
  static const String storageItemsKey = 'items';
  static const int storageVersion = 1;
  static const String payloadSeparator = ':';

  static const String smallIcon = '@drawable/ic_notification';
  static const String largeIcon = '@drawable/ic_notification_large';

  static const String keyId = 'id';
  static const String keyOwner = 'owner';
  static const String keyTitle = 'title';
  static const String keyBody = 'body';
  static const String keyHour = 'hour';
  static const String keyMinute = 'minute';
  static const String keyWeekdays = 'weekdays';
  static const String keyPayload = 'payload';
}
