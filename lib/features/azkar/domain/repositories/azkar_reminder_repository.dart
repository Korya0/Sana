import 'package:sana/core/error/result.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';

abstract interface class AzkarReminderRepository {
  // Load
  Future<Result<List<AzkarReminderEntity>>> load();

  // Save
  Future<Result<void>> save(AzkarReminderEntity reminder);

  // Delete
  Future<Result<void>> delete(String notificationId);

  // Delete by category
  Future<Result<void>> deleteByCategory(String categoryId);
}
