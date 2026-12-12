import 'package:sana/features/azkar/data/constants/azkar_reminder_constants.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

class AzkarReminderModel extends AzkarReminderEntity {
  // Creates model
  const AzkarReminderModel({
    required super.categoryId,
    required super.categoryName,
    required super.notificationId,
    required super.hour,
    required super.minute,
    required super.weekdays,
  });

  // Parses JSON. A record missing a required field throws, so the store
  // skips and logs it instead of losing the whole list.
  factory AzkarReminderModel.fromJson(Map<String, dynamic> json) {
    String readString(String key, String legacyKey) {
      final value = json[key] ?? json[legacyKey];
      if (value is! String) {
        throw FormatException('missing string field $key');
      }
      return value;
    }

    final hour = json[AzkarReminderConstants.keyHour];
    final minute = json[AzkarReminderConstants.keyMinute];
    final rawWeekdays = json[AzkarReminderConstants.keyWeekdays];
    if (hour is! int || minute is! int || rawWeekdays is! List<dynamic>) {
      throw const FormatException('malformed reminder record');
    }
    final weekdays = <int>{};
    for (final day in rawWeekdays) {
      if (day is! int) {
        throw const FormatException('malformed weekday');
      }
      weekdays.add(day);
    }

    return AzkarReminderModel(
      categoryId: readString(
        AzkarReminderConstants.keyCategoryId,
        AzkarReminderConstants.legacyKeyCategoryId,
      ),
      categoryName: readString(
        AzkarReminderConstants.keyCategoryName,
        AzkarReminderConstants.legacyKeyCategoryName,
      ),
      notificationId: readString(
        AzkarReminderConstants.keyNotificationId,
        AzkarReminderConstants.legacyKeyNotificationId,
      ),
      hour: hour,
      minute: minute,
      weekdays: weekdays,
    );
  }

  // Maps entity
  factory AzkarReminderModel.fromEntity(AzkarReminderEntity entity) =>
      AzkarReminderModel(
        categoryId: entity.categoryId,
        categoryName: entity.categoryName,
        notificationId: entity.notificationId,
        hour: entity.hour,
        minute: entity.minute,
        weekdays: entity.weekdays,
      );

  // Serializes JSON
  Map<String, dynamic> toJson() => {
    AzkarReminderConstants.keyCategoryId: categoryId,
    AzkarReminderConstants.keyCategoryName: categoryName,
    AzkarReminderConstants.keyNotificationId: notificationId,
    AzkarReminderConstants.keyHour: hour,
    AzkarReminderConstants.keyMinute: minute,
    AzkarReminderConstants.keyWeekdays: weekdays.toList()..sort(),
  };
}
