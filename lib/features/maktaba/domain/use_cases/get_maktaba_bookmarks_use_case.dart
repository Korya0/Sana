import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';

class GetMaktabaBookmarksUseCase {
  // Creates use case
  GetMaktabaBookmarksUseCase(this._repository);

  final MaktabaRepository _repository;

  // Every saved bookmark
  Future<Result<List<MaktabaBookmarkEntity>>> call() =>
      _repository.getBookmarks();

  // Bookmarks already read this session, or null
  List<MaktabaBookmarkEntity>? snapshot() => _repository.bookmarksSnapshot();
}
