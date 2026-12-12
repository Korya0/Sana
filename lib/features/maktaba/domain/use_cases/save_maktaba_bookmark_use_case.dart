import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class SaveMaktabaBookmarkUseCase {
  // Creates use case
  SaveMaktabaBookmarkUseCase(this._repository);

  final MaktabaRepository _repository;

  // Saves a page as a bookmark
  Future<Result<void>> call(MaktabaBookmarkEntity bookmark) =>
      _repository.saveBookmark(bookmark);
}
