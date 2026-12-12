import 'package:sana/core/services/local_storage/app_key_value_store.dart';
import 'package:sana/core/services/local_storage/app_storage_keys.dart';
import 'package:sana/features/azkar/data/data_sources/azkar_tasbeeh_settings_local_data_source.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';

class AzkarTasbeehSettingsLocalDataSourceImpl
    implements AzkarTasbeehSettingsLocalDataSource {
  const AzkarTasbeehSettingsLocalDataSourceImpl(this._storage);

  final AppKeyValueStore _storage;

  // Load
  @override
  AzkarTasbeehSettingsEntity load() {
    final savedFontSize = _storage.read<double>(
      AppStorageKeys.readingFontSize,
    );
    final savedHaptic = _storage.read<bool>(
      AppStorageKeys.readingHapticFeedback,
    );
    final savedVolumeButtons = _storage.read<bool>(
      AppStorageKeys.readingVolumeButtonCount,
    );

    return AzkarTasbeehSettingsEntity(
      fontSize: savedFontSize ?? AzkarTasbeehSettingsEntity.defaultFontSize,
      hapticFeedbackEnabled:
          savedHaptic ??
          AzkarTasbeehSettingsEntity.defaultHapticFeedbackEnabled,
      volumeButtonCountEnabled:
          savedVolumeButtons ??
          AzkarTasbeehSettingsEntity.defaultVolumeButtonCountEnabled,
    );
  }

  // Save
  @override
  Future<void> save(AzkarTasbeehSettingsEntity settings) async {
    await _storage.write(
      AppStorageKeys.readingFontSize,
      settings.fontSize,
    );
    await _storage.write(
      AppStorageKeys.readingHapticFeedback,
      settings.hapticFeedbackEnabled,
    );
    await _storage.write(
      AppStorageKeys.readingVolumeButtonCount,
      settings.volumeButtonCountEnabled,
    );
  }
}
