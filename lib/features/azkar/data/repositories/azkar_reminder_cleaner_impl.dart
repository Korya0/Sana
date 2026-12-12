import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/notifications/notification_service.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_cleaner.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';

class AzkarReminderCleanerImpl implements AzkarReminderCleaner {
  // Creates cleaner
  const AzkarReminderCleanerImpl(this._repository, this._notificationService);

  final AzkarReminderRepository _repository;
  final NotificationService _notificationService;

  // Delete by category
  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
    final loaded = await _repository.load();
    final targets = switch (loaded) {
      Success(data: final items) =>
        items.where((item) => item.categoryId == categoryId).toList(),
      FailureResult() => const <AzkarReminderEntity>[],
    };

    // Cancel after the record is gone, so a failed delete keeps the schedule.
    final result = await _repository.deleteByCategory(categoryId);
    if (result is Success<void>) {
      for (final item in targets) {
        await _notificationService.cancel(item.notificationId);
      }
    }
    return result;
  }
}
