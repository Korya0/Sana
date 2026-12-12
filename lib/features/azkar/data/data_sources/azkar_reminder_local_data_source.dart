import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

abstract interface class AzkarReminderLocalDataSource {
  // Load
  Future<List<AzkarReminderEntity>> load();

  // True when the stored payload could not be read at all.
  bool get hasUnreadableData;

  // Save one reminder (serialized by the underlying store)
  Future<void> saveReminder(AzkarReminderEntity reminder);

  // Delete one reminder by notification id (serialized)
  Future<void> deleteReminder(String notificationId);
}
