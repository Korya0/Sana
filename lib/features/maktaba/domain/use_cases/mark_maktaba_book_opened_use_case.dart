import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class MarkMaktabaBookOpenedUseCase {
  // Creates use case
  MarkMaktabaBookOpenedUseCase(this._repository);

  final MaktabaRepository _repository;

  // Records a book as started for the home card
  Future<Result<void>> call(String id) => _repository.markBookOpened(id);
}
