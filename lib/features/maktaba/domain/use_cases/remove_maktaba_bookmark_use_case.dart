import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class RemoveMaktabaBookmarkUseCase {
  // Creates use case
  RemoveMaktabaBookmarkUseCase(this._repository);

  final MaktabaRepository _repository;

  // Removes the bookmark of one page
  Future<Result<void>> call(String key) => _repository.removeBookmark(key);
}
