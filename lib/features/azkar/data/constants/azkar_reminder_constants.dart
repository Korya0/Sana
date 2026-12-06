import 'package:sana/features/azkar/domain/extensions/custom_category_id_extension.dart';

abstract final class AzkarReminderConstants {
  static const String storageKey = 'azkar_reminders';
  static const String owner = 'azkar';
  static const String notificationIdPrefix = 'azkar_';
  static const int maxCategoriesWithReminder = 5;

  static const Set<String> eligibleBuiltInCategoryIds = <String>{
    'morning',
    'evening',
    'waking_up',
    'sleep',
  };

  // Whether reminders are supported for this category
  static bool isCategoryEligible(String categoryId) =>
      categoryId.isNotEmpty &&
      (categoryId.isCustomCategoryId ||
          eligibleBuiltInCategoryIds.contains(categoryId));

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
