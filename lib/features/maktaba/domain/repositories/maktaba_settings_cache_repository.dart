import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

abstract class MaktabaSettingsCacheRepository {
  // Reads the saved library settings
  Future<Result<MaktabaSettingsEntity>> getSettings();

  // Persists the library settings
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings);

  // Total size of the downloaded texts in megabytes
  Future<Result<double>> getCacheSizeMegabytes();

  // Deletes every downloaded text
  Future<Result<void>> clearCache();
}
