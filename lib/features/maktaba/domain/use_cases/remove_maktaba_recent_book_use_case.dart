import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class RemoveMaktabaRecentBookUseCase {
  // Creates use case
  RemoveMaktabaRecentBookUseCase(this._repository);

  final MaktabaRepository _repository;

  // Forgets a started book, keeping its saved reading position
  Future<Result<void>> call(String id) => _repository.removeRecentBook(id);
}
