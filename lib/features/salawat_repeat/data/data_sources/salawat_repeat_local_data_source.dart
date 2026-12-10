import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';

/// Reads and writes the saved reminder settings.
abstract interface class SalawatRepeatLocalDataSource {
  /// Reads the saved settings, falling back to the defaults.
  SalawatRepeatSettingsEntity load();

  /// Writes the settings.
  Future<void> save(SalawatRepeatSettingsEntity settings);
}
