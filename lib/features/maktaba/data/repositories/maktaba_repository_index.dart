import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_book_maps.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';

mixin MaktabaRepositoryIndexMixin {
  MaktabaCatalogDataSource get catalogDataSource;
  MaktabaSettingsDataSource get settingsDataSource;
  AppLogger get logger;
  Future<List<BookEntity>>? get catalogFuture;
  set catalogFuture(Future<List<BookEntity>>? value);
  List<BookEntity>? get catalogSnapshot;
  set catalogSnapshot(List<BookEntity>? value);
  Map<String, BookEntity>? get catalogById;
  set catalogById(Map<String, BookEntity>? value);

  // Loads the bundled index once per session
  Future<List<BookEntity>> catalog() async {
    final snapshot = catalogSnapshot;
    if (snapshot != null) return snapshot;
    try {
      final loaded = await (catalogFuture ??= catalogDataSource.loadCatalog());
      catalogSnapshot = loaded;
      catalogById = <String, BookEntity>{
        for (final book in loaded) book.id: book,
      };
      return loaded;
    } on Object {
      catalogFuture = null;
      rethrow;
    }
  }

  // Loads categories with live counts
  Future<Result<List<MaktabaCategoryEntity>>> getCategories() async {
    try {
      final loaded = await catalog();
      final settings = settingsDataSource.read();
      final counts = <String, int>{};
      for (final book in loaded) {
        if (settings.hideShia && book.isShia) continue;
        counts[book.categoryKey] = (counts[book.categoryKey] ?? 0) + 1;
      }
      counts['hadith'] = (counts['hadith'] ?? 0) + maktabaHadithSources.length;
      counts['tafsir'] = (counts['tafsir'] ?? 0) + maktabaTafsirSources.length;
      return Result.success(<MaktabaCategoryEntity>[
        for (final key in maktabaCategoryOrder)
          MaktabaCategoryEntity(category: key, count: counts[key] ?? 0),
      ]);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getCategories failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Loads the books of one category
  Future<Result<List<BookEntity>>> getBooks(String categoryKey) async {
    try {
      final loaded = await catalog();
      final settings = settingsDataSource.read();
      final books = <BookEntity>[
        if (categoryKey == 'hadith')
          for (final source in maktabaHadithSources) hadithSourceBook(source),
        if (categoryKey == 'tafsir')
          for (final source in maktabaTafsirSources) tafsirSourceBook(source),
        for (final book in loaded)
          if (book.categoryKey == categoryKey &&
              !(settings.hideShia && book.isShia))
            book,
      ];
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getBooks failed for $categoryKey',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBooksLoadError),
      );
    }
  }
}
