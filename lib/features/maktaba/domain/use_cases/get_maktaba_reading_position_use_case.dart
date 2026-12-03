import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaReadingPositionUseCase {
  // Creates use case
  GetMaktabaReadingPositionUseCase(this._repository);

  final MaktabaRepository _repository;

  // Last reading position of a book, or null when it was never opened
  Future<Result<MaktabaReadingPositionEntity?>> call(String key) =>
      _repository.getReadingPosition(key);

  // Synchronous reading position, for the first frame of a local screen
  MaktabaReadingPositionEntity? snapshot(String key) =>
      _repository.readingPositionSnapshot(key);
}
