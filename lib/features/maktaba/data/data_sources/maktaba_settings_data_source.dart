import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';

abstract interface class MaktabaSettingsDataSource {
  // Reads the saved library settings
  MaktabaSettingsEntity read();

  // Persists the library settings
  Future<void> write(MaktabaSettingsEntity settings);
}
