import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

abstract interface class AzkarReminderLocalDataSource {
  // Load
  List<AzkarReminderEntity> load();

  // Save
  Future<void> save(List<AzkarReminderEntity> reminders);
}
