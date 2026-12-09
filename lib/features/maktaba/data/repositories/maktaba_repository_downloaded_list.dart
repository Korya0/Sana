import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_book_maps.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

mixin MaktabaRepositoryDownloadedListMixin {
  AppLogger get logger;
  MaktabaDownloadedDataSource get downloadedDataSource;
  List<BookEntity>? get catalogSnapshot;
  List<BookEntity>? get downloadedSnapshot;
  set downloadedSnapshot(List<BookEntity>? value);

  // Implemented by the search mixin.
  Future<BookEntity?> bookById(String id);
  BookEntity? bookSnapshot(String id);

  // Books whose text is saved on the device, newest download first; ids that
  // no longer resolve (an old index) are skipped.
  Future<Result<List<BookEntity>>> getDownloadedBooks() async {
    try {
      final ids = downloadedDataSource.readIds();
      if (ids.isEmpty) {
        downloadedSnapshot = <BookEntity>[];
        return const Result.success(<BookEntity>[]);
      }
      final books = <BookEntity>[];
      for (final id in ids) {
        final book = await bookById(id);
        if (book != null) books.add(book);
      }
      downloadedSnapshot = books;
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: getDownloadedBooks failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Resolves the saved ids without touching the network. The index is needed
  // to turn an id back into a book, so this returns null until it has loaded.
  List<BookEntity>? downloadedBooksSnapshot() {
    final cached = downloadedSnapshot;
    if (cached != null) return cached;
    final loadedCatalog = catalogSnapshot;
    if (loadedCatalog == null) return null;
    try {
      final ids = downloadedDataSource.readIds();
      if (ids.isEmpty) return downloadedSnapshot = <BookEntity>[];
      final byId = <String, BookEntity>{
        for (final source in maktabaHadithSources)
          source.edition: hadithSourceBook(source),
        for (final source in maktabaTafsirSources)
          source.id: tafsirSourceBook(source),
        for (final book in loadedCatalog) book.id: book,
      };
      return downloadedSnapshot = <BookEntity>[
        for (final id in ids) ?byId[id],
      ];
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: downloadedBooksSnapshot failed',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  // True when a tafsir other than [id] is still downloaded and needs the
  // shared Quran file
  bool hasOtherDownloadedTafsir(String id) {
    for (final otherId in downloadedDataSource.readIds()) {
      if (otherId == id) continue;
      if (bookSnapshot(otherId)?.kind == BookKind.tafsir) return true;
    }
    return false;
  }
}
