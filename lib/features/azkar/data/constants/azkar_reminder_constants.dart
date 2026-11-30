import 'package:sana/features/azkar/domain/extensions/custom_category_id_extension.dart';

abstract final class AzkarReminderConstants {
  static const String storageKey = 'azkar_reminders';
  static const String owner = 'azkar';
  static const String notificationIdPrefix = 'azkar-';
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

  static const String keyCategoryId = 'categoryId';
  static const String keyCategoryName = 'categoryName';
  static const String keyNotificationId = 'notificationId';
  static const String keyHour = 'hour';
  static const String keyMinute = 'minute';
  static const String keyWeekdays = 'weekdays';
}
