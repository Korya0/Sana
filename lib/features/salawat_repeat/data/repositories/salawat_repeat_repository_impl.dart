import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_local_data_source.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_schedule_request.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/repositories/salawat_repeat_repository.dart';

/// Repository implementation over the local store and native scheduler.
class SalawatRepeatRepositoryImpl implements SalawatRepeatRepository {
  // Creates repository
  const SalawatRepeatRepositoryImpl(this._local, this._scheduler, this._logger);

  final SalawatRepeatLocalDataSource _local;
  final SalawatRepeatSchedulerDataSource _scheduler;
  final AppLogger _logger;

  // Load
  @override
  Future<Result<SalawatRepeatSettingsEntity>> load() async {
    try {
      return Success(_local.load());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'SalawatRepeatRepository: load failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.salawatRepeatLoadError),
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
  Future<Result<void>> preview(SalawatRepeatSound sound) async {
    try {
      final played = await _scheduler.preview(sound.key);
      if (!played) {
        return const FailureResult(
          UnknownFailure(message: AppStrings.salawatRepeatPreviewError),
        );
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'SalawatRepeatRepository: preview failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.salawatRepeatPreviewError),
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
        'SalawatRepeatRepository: stopPreview failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  // Confirmation shown on every save
  @override
  Future<Result<bool>> confirm(
    SalawatRepeatSettingsEntity settings,
    String body,
  ) async {
    try {
      final shown = await _scheduler.confirm(
        SalawatRepeatScheduleRequest(
          settings: settings,
          title: AppStrings.salawatRepeatConfirmTitle,
          body: body,
          channelId: SalawatRepeatConstants.channelIdFor(settings.sound.key),
          channelName: AppStrings.salawatRepeatChannelName,
          notificationId: SalawatRepeatConstants.notificationId,
        ),
      );
      return Success(shown);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'SalawatRepeatRepository: confirm failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.salawatRepeatSaveError),
      );
    }
  }

  // Save and sync
  @override
  Future<Result<DateTime?>> save(
    SalawatRepeatSettingsEntity settings, {
    bool resync = false,
  }) async {
    try {
      await _local.save(settings);
      if (!settings.isEnabled) {
        await _scheduler.cancel();
        return const Success(null);
      }
      final next = await _scheduler.sync(
        SalawatRepeatScheduleRequest(
          settings: settings,
          title: AppStrings.salawatRepeatNotificationTitle,
          body: AppStrings.salawatRepeatNotificationBody,
          channelId: SalawatRepeatConstants.channelIdFor(settings.sound.key),
          channelName: AppStrings.salawatRepeatChannelName,
          notificationId: SalawatRepeatConstants.notificationId,
          resync: resync,
        ),
      );
      return Success(next);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'SalawatRepeatRepository: save failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult(
        UnknownFailure(message: AppStrings.salawatRepeatSaveError),
      );
    }
  }
}
