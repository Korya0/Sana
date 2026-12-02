import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class MarkMaktabaBookOpenedUseCase {
  // Creates use case
  MarkMaktabaBookOpenedUseCase(this._repository);

  final MaktabaRepository _repository;

  // Records a book as opened for the home recent row
  Future<Result<void>> call(String id) => _repository.markBookOpened(id);
}
