import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_local_data_source.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_schedule_request.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/repositories/dhikr_repeat_repository.dart';

/// Repository implementation over the local store and native scheduler.
class DhikrRepeatRepositoryImpl implements DhikrRepeatRepository {
  // Creates repository
  const DhikrRepeatRepositoryImpl(this._local, this._scheduler, this._logger);

  final DhikrRepeatLocalDataSource _local;
  final DhikrRepeatSchedulerDataSource _scheduler;
  final AppLogger _logger;

  // Load
  @override
  Future<Result<DhikrRepeatSettingsEntity>> load() async {
    try {
      return Success(_local.load());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatRepository: load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.dhikrRepeatLoadError),
      );
    }
  }

  // Resync
  @override
  Future<Result<DateTime?>> resync() async {
    final loaded = await load();
    switch (loaded) {
      case Success(:final data):
        return save(data, resync: true);
      case FailureResult(:final failure):
        return FailureResult(failure);
    }
  }

  // Preview
  @override
  Future<Result<void>> preview(DhikrRepeatSound sound) async {
    try {
      final played = await _scheduler.preview(sound.key);
      if (!played) {
        return const FailureResult(
          UnknownFailure(message: AppStrings.dhikrRepeatPreviewError),
        );
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatRepository: preview failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.dhikrRepeatPreviewError),
      );
    }
  }

  // Stop preview
  @override
  Future<void> stopPreview() async {
    try {
      await _scheduler.stopPreview();
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatRepository: stopPreview failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // Confirmation shown on every save
  @override
  Future<Result<bool>> confirm(
    DhikrRepeatSettingsEntity settings,
    String body,
  ) async {
    try {
      final shown = await _scheduler.confirm(
        DhikrRepeatScheduleRequest(
          settings: settings,
          title: AppStrings.dhikrRepeatConfirmTitle,
          body: body,
          channelId: DhikrRepeatConstants.channelIdFor(settings.sound.key),
          channelName: AppStrings.dhikrRepeatChannelName,
          notificationId: DhikrRepeatConstants.notificationId,
        ),
      );
      return Success(shown);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatRepository: confirm failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.dhikrRepeatSaveError),
      );
    }
  }

  // Save and sync
  @override
  Future<Result<DateTime?>> save(
    DhikrRepeatSettingsEntity settings, {
    bool resync = false,
  }) async {
    try {
      await _local.save(settings);
      if (!settings.isEnabled) {
        await _scheduler.cancel();
        return const Success(null);
      }
      final next = await _scheduler.sync(
        DhikrRepeatScheduleRequest(
          settings: settings,
          title: AppStrings.dhikrRepeatNotificationTitle,
          body: AppStrings.dhikrRepeatNotificationBody,
          channelId: DhikrRepeatConstants.channelIdFor(settings.sound.key),
          channelName: AppStrings.dhikrRepeatChannelName,
          notificationId: DhikrRepeatConstants.notificationId,
          resync: resync,
        ),
      );
      return Success(next);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'DhikrRepeatRepository: save failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.dhikrRepeatSaveError),
      );
    }
  }
}
