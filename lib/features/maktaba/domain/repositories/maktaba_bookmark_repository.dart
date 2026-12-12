import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';

abstract class MaktabaBookmarkRepository {
  // Every saved bookmark, grouped by book in the order they were marked
  Future<Result<List<MaktabaBookmarkEntity>>> getBookmarks();

  // Bookmarks already read this session, or null before the first read
  List<MaktabaBookmarkEntity>? bookmarksSnapshot();

  // Adds a bookmark, replacing one already saved at the same page
  Future<Result<void>> saveBookmark(MaktabaBookmarkEntity bookmark);

  // Removes the bookmark of one page
  Future<Result<void>> removeBookmark(String key);
}
