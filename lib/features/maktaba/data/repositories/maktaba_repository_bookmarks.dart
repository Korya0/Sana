import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';

mixin MaktabaRepositoryBookmarksMixin {
  AppLogger get logger;
  MaktabaBookmarkDataSource get bookmarkDataSource;
  List<MaktabaBookmarkEntity>? get bookmarksCache;
  set bookmarksCache(List<MaktabaBookmarkEntity>? value);

  // Every saved bookmark, in the order they were marked
  Future<Result<List<MaktabaBookmarkEntity>>> getBookmarks() async {
    try {
      final bookmarks = bookmarkDataSource.read();
      bookmarksCache = bookmarks;
      return Result.success(bookmarks);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getBookmarks failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBookmarkSaveError),
      );
    }
  }

  // Bookmarks already read this session, or null
  List<MaktabaBookmarkEntity>? bookmarksSnapshot() => bookmarksCache;

  // Adds a bookmark, replacing one already saved at the same page
  Future<Result<void>> saveBookmark(MaktabaBookmarkEntity bookmark) async {
    try {
      final bookmarks = bookmarkDataSource.read()
        ..removeWhere((item) => item.key == bookmark.key)
        ..add(bookmark);
      await bookmarkDataSource.write(bookmarks);
      bookmarksCache = bookmarks;
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: saveBookmark failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBookmarkSaveError),
      );
    }
  }

  // Removes the bookmark of one page
  Future<Result<void>> removeBookmark(String key) async {
    try {
      final bookmarks = bookmarkDataSource.read()
        ..removeWhere((item) => item.key == key);
      await bookmarkDataSource.write(bookmarks);
      bookmarksCache = bookmarks;
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: removeBookmark failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBookmarkSaveError),
      );
    }
  }
}
