import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_book_maps.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

mixin MaktabaRepositorySearchMixin {
  AppLogger get logger;
  MaktabaSettingsDataSource get settingsDataSource;
  Map<String, BookEntity>? get catalogById;

  // Implemented by the index mixin.
  Future<List<BookEntity>> catalog();

  // Searches the whole index by title or author
  Future<Result<List<BookEntity>>> searchBooks(String query) async {
    try {
      final tokens = maktabaSearchTokens(query);
      if (tokens.isEmpty) return const Result.success(<BookEntity>[]);

      final loaded = await catalog();
      final settings = settingsDataSource.read();
      final results = <BookEntity>[];
      final pool = <BookEntity>[
        for (final source in maktabaHadithSources) hadithSourceBook(source),
        for (final source in maktabaTafsirSources) tafsirSourceBook(source),
        for (final book in loaded)
          if (!(settings.hideShia && book.isShia)) book,
      ];

      for (final book in pool) {
        if (!tokens.every(book.normalized.contains)) continue;
        results.add(book);
        if (results.length >= MaktabaConstants.searchLimit) break;
      }
      return Result.success(results);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: searchBooks failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBooksLoadError),
      );
    }
  }

  // Resolves one book by its stable id
  Future<Result<BookEntity>> findBook(String id) async {
    try {
      final book = await bookById(id);
      if (book != null) return Result.success(book);
      return const Result.failure(
        GeneralFailure(message: AppStrings.maktabaNoBooks),
      );
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: findBook failed for $id',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Resolves a book without I/O once the index or a static source is ready.
  // Hadith and tafsir books never need the index, so they are always instant.
  BookEntity? bookSnapshot(String id) {
    for (final source in maktabaHadithSources) {
      if (source.edition == id) return hadithSourceBook(source);
    }
    for (final source in maktabaTafsirSources) {
      if (source.id == id) return tafsirSourceBook(source);
    }
    return catalogById?[id];
  }

  // Shared lookup for findBook and the recent list: sources first, then the
  // bundled index; null when the id no longer resolves.
  Future<BookEntity?> bookById(String id) async {
    final snapshot = bookSnapshot(id);
    if (snapshot != null) return snapshot;
    final loaded = await catalog();
    for (final book in loaded) {
      if (book.id == id) return book;
    }
    return null;
  }
}
