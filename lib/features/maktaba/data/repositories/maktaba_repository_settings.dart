import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

mixin MaktabaRepositorySettingsMixin {
  AppLogger get logger;
  MaktabaSettingsDataSource get settingsDataSource;

  // Reads the saved library settings
  Future<Result<MaktabaSettingsEntity>> getSettings() async {
    try {
      return Result.success(settingsDataSource.read());
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Persists the library settings
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings) async {
    try {
      await settingsDataSource.write(settings);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: updateSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaFontSizeSaveError),
      );
    }
  }
}
