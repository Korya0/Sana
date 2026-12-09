import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';

mixin MaktabaRepositoryRecentMixin {
  AppLogger get logger;
  MaktabaRecentDataSource get recentDataSource;
  MaktabaSettingsDataSource get settingsDataSource;

  // Implemented by the search mixin.
  Future<BookEntity?> bookById(String id);

  // Most recently opened books, newest first
  Future<Result<List<BookEntity>>> getRecentBooks() async {
    try {
      final ids = recentDataSource.readIds();
      if (ids.isEmpty) return const Result.success(<BookEntity>[]);
      final settings = settingsDataSource.read();
      final books = <BookEntity>[];
      for (final id in ids) {
        final book = await bookById(id);
        if (book == null) continue;
        if (settings.hideShia && book.isShia) continue;
        books.add(book);
      }
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getRecentBooks failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Records a book as opened, moving it to the front of the recent list
  Future<Result<void>> markBookOpened(String id) async {
    try {
      final ids = recentDataSource.readIds()..remove(id);
      ids.insert(0, id);
      if (ids.length > AppConstants.maktabaRecentBooksStoredLimit) {
        ids.removeRange(
          AppConstants.maktabaRecentBooksStoredLimit,
          ids.length,
        );
      }
      await recentDataSource.writeIds(ids);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: markBookOpened failed for $id',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }
}
