import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_reminder_local_data_source.dart';
import 'package:sana/features/azkar/domain/entities/azkar_reminder_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_reminder_repository.dart';

class AzkarReminderRepositoryImpl implements AzkarReminderRepository {
  const AzkarReminderRepositoryImpl(this._dataSource, this._logger);

  final AzkarReminderLocalDataSource _dataSource;
  final AppLogger _logger;

  // Load
  @override
  Future<Result<List<AzkarReminderEntity>>> load() async {
    try {
      final items = await _dataSource.load();
      // A totally unreadable payload is a failure, not an empty list:
      // the user's reminders look deleted otherwise.
      if (_dataSource.hasUnreadableData) {
        return const Result.failure(
          CacheFailure(message: AppStrings.azkarReminderLoadError),
        );
      }
      return Result.success(items);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarReminderRepository: load failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.azkarReminderLoadError),
      );
    }
  }

  // Save
  @override
  Future<Result<void>> save(AzkarReminderEntity reminder) async {
    try {
      await _dataSource.saveReminder(reminder);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarReminderRepository: save failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.azkarReminderSaveError),
      );
    }
  }

  // Delete
  @override
  Future<Result<void>> delete(String notificationId) async {
    try {
      await _dataSource.deleteReminder(notificationId);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarReminderRepository: delete failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.azkarReminderDeleteError),
      );
    }
  }

  // Delete by category
  @override
  Future<Result<void>> deleteByCategory(String categoryId) async {
    try {
      final items = await _dataSource.load();
      for (final item in items) {
        if (item.categoryId == categoryId) {
          await _dataSource.deleteReminder(item.notificationId);
        }
      }
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarReminderRepository: deleteByCategory failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.azkarReminderCategoryDeleteError),
      );
    }
  }
}
