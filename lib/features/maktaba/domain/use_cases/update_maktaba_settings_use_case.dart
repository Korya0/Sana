import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class UpdateMaktabaSettingsUseCase {
  // Creates use case
  UpdateMaktabaSettingsUseCase(this._repository);

  final MaktabaRepository _repository;

  // Persists the library settings
  Future<Result<void>> call(MaktabaSettingsEntity settings) =>
      _repository.updateSettings(settings);
}
