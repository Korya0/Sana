import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

mixin MaktabaRepositoryDeleteDownloadMixin {
  AppLogger get logger;
  MaktabaCacheDataSource get cacheDataSource;
  MaktabaDownloadedDataSource get downloadedDataSource;
  List<BookEntity>? get downloadedSnapshot;
  set downloadedSnapshot(List<BookEntity>? value);
  Map<String, ParsedBookEntity> get parsedBooks;
  Map<String, List<PassageEntity>> get hadithCache;
  Map<String, Map<int, String>> get tafsirCache;

  // Implemented by the downloads and search mixins.
  Iterable<String> bookUrls(BookEntity book);
  bool hasOtherDownloadedTafsir(String id);

  // Removes the saved files of one book; the session copies go with them so
  // the next read fetches online again
  Future<Result<void>> deleteBookDownload(BookEntity book) async {
    try {
      // The Quran file is shared by every tafsir, so it only goes when the
      // last downloaded tafsir is removed.
      final keepQuran =
          book.kind == BookKind.tafsir && hasOtherDownloadedTafsir(book.id);
      for (final url in bookUrls(book)) {
        if (keepQuran && url == MaktabaConstants.quranUrl) continue;
        await cacheDataSource.deleteText(url);
      }
      await forgetDownload(book.id);
      removeFromDownloadedSnapshot(book.id);
      parsedBooks.remove(book.id);
      hadithCache.removeWhere(
        (key, _) => key.startsWith('${book.reference}/'),
      );
      tafsirCache.removeWhere(
        (key, _) => key.startsWith('${book.reference}/'),
      );
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: deleteBookDownload failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaDownloadError),
      );
    }
  }

  // Records a finished download so «كتبي» can list it, newest first
  Future<void> rememberDownload(String id) async {
    final ids = downloadedDataSource.readIds()..remove(id);
    ids.insert(0, id);
    await downloadedDataSource.writeIds(ids);
  }

  // Drops a book from «كتبي» once its saved text is gone
  Future<void> forgetDownload(String id) async {
    final ids = downloadedDataSource.readIds();
    if (!ids.contains(id)) return;
    ids.remove(id);
    await downloadedDataSource.writeIds(ids);
  }

  // Keeps the synchronous «كتبي» list in step with a finished download
  void addToDownloadedSnapshot(BookEntity book) {
    final current = downloadedSnapshot;
    if (current == null) return;
    downloadedSnapshot = <BookEntity>[
      book,
      ...current.where((item) => item.id != book.id),
    ];
  }

  // Keeps the synchronous «كتبي» list in step with a deleted download
  void removeFromDownloadedSnapshot(String id) {
    final current = downloadedSnapshot;
    if (current == null) return;
    downloadedSnapshot = <BookEntity>[
      ...current.where((item) => item.id != id),
    ];
  }
}
