import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';

abstract interface class AzkarTasbeehSettingsLocalDataSource {
  // Load
  AzkarTasbeehSettingsEntity load();

  // Save
  Future<void> save(AzkarTasbeehSettingsEntity settings);
}
