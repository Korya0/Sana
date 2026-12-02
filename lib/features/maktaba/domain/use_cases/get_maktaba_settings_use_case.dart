import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaSettingsUseCase {
  // Creates use case
  GetMaktabaSettingsUseCase(this._repository);

  final MaktabaRepository _repository;

  // Reads the saved library settings
  Future<Result<MaktabaSettingsEntity>> call() => _repository.getSettings();
}
