import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

mixin MaktabaRepositoryDownloadsMixin {
  AppLogger get logger;
  MaktabaCacheDataSource get cacheDataSource;
  MaktabaDownloadedDataSource get downloadedDataSource;

  // Implemented by the files and delete-download mixins.
  Future<void> downloadAll(Iterable<String> urls);
  Future<void> rememberDownload(String id);
  void addToDownloadedSnapshot(BookEntity book);
  Result<T> downloadFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  );

  // Downloads and saves a book for offline reading. OpenITI is one file;
  // hadith collections and tafsirs are made of one file per section/surah.
  Future<Result<void>> downloadBook(BookEntity book) async {
    try {
      await downloadAll(bookUrls(book));
      await rememberDownload(book.id);
      addToDownloadedSnapshot(book);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      return downloadFailure(
        'MaktabaRepository: downloadBook failed for ${book.id}',
        error,
        stackTrace,
      );
    }
  }

  // Whether every file of a book is saved on the device
  Future<Result<bool>> isBookDownloaded(BookEntity book) async {
    try {
      final urls = bookUrls(book).toList();
      if (urls.isEmpty) return const Result.success(false);
      for (final url in urls) {
        if (!await cacheDataSource.hasText(url)) {
          return const Result.success(false);
        }
      }
      return const Result.success(true);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: isBookDownloaded failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.success(false);
    }
  }

  // The saved id list is the synchronous record of finished downloads
  bool isBookDownloadedSnapshot(BookEntity book) {
    try {
      return downloadedDataSource.readIds().contains(book.id);
    } on Object catch (error, stackTrace) {
      logger.error(
        'MaktabaRepository: isBookDownloadedSnapshot failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  // Source URLs that make up a book
  Iterable<String> bookUrls(BookEntity book) sync* {
    switch (book.kind) {
      case BookKind.openiti:
        yield MaktabaConstants.openitiUrl(book.reference);
      case BookKind.hadith:
        final sections = maktabaHadithSections[book.reference] ?? const {};
        final numbers = sections.keys.toList()..sort();
        for (final number in numbers) {
          yield MaktabaConstants.hadithSectionUrl(book.reference, number);
        }
      case BookKind.tafsir:
        for (var surah = 1; surah <= maktabaSurahNames.length; surah++) {
          yield MaktabaConstants.tafsirUrl(book.reference, surah);
        }
        // The Quran text is part of the tafsir page, so a saved tafsir keeps
        // it too and stays readable offline.
        yield MaktabaConstants.quranUrl;
    }
  }
}
