import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_tasbeeh_settings_local_data_source.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/repositories/azkar_tasbeeh_settings_repository.dart';

class AzkarTasbeehSettingsRepositoryImpl
    implements AzkarTasbeehSettingsRepository {
  // Creates repository
  AzkarTasbeehSettingsRepositoryImpl(this._dataSource, this._logger);

  final AzkarTasbeehSettingsLocalDataSource _dataSource;
  final AppLogger _logger;

  // Loads settings
  @override
  Future<Result<AzkarTasbeehSettingsEntity>> getAzkarTasbeehSettings() async {
    try {
      return Result.success(_dataSource.load());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarTasbeehSettingsRepository: getAzkarTasbeehSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.loadSettingsError),
      );
    }
  }

  // Saves settings
  @override
  Future<Result<void>> updateAzkarTasbeehSettings(
    AzkarTasbeehSettingsEntity settings,
  ) async {
    try {
      await _dataSource.save(settings);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'AzkarTasbeehSettingsRepository: updateAzkarTasbeehSettings failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.saveSettingsError),
      );
    }
  }
}
