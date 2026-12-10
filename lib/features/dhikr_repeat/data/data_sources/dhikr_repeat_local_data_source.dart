import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';

/// Reads and writes the saved reminder settings.
abstract interface class DhikrRepeatLocalDataSource {
  /// Reads the saved settings, falling back to the defaults.
  DhikrRepeatSettingsEntity load();

  /// Writes the settings.
  Future<void> save(DhikrRepeatSettingsEntity settings);
}
