import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class SaveMaktabaReadingPositionUseCase {
  // Creates use case
  SaveMaktabaReadingPositionUseCase(this._repository);

  final MaktabaRepository _repository;

  // Persists the reading position of one book
  Future<Result<void>> call(
    String key,
    MaktabaReadingPositionEntity position,
  ) => _repository.saveReadingPosition(key, position);
}
