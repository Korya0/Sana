import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_sources.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/parsers/maktaba_parsers.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

class MaktabaRepositoryImpl implements MaktabaRepository {
  // Creates repository
  MaktabaRepositoryImpl({
    required MaktabaCatalogDataSource catalogDataSource,
    required MaktabaRemoteDataSource remoteDataSource,
    required MaktabaCacheDataSource cacheDataSource,
    required MaktabaDownloadedDataSource downloadedDataSource,
    required MaktabaSettingsDataSource settingsDataSource,
    required MaktabaRecentDataSource recentDataSource,
    required MaktabaReadingPositionDataSource readingPositionDataSource,
    AppLogger logger = const AppLogger(),
  }) : _catalogDataSource = catalogDataSource,
       _remoteDataSource = remoteDataSource,
       _cacheDataSource = cacheDataSource,
       _downloadedDataSource = downloadedDataSource,
       _settingsDataSource = settingsDataSource,
       _recentDataSource = recentDataSource,
       _readingPositionDataSource = readingPositionDataSource,
       _logger = logger;

  final MaktabaCatalogDataSource _catalogDataSource;
  final MaktabaRemoteDataSource _remoteDataSource;
  final MaktabaCacheDataSource _cacheDataSource;
  final MaktabaDownloadedDataSource _downloadedDataSource;
  final MaktabaSettingsDataSource _settingsDataSource;
  final MaktabaRecentDataSource _recentDataSource;
  final MaktabaReadingPositionDataSource _readingPositionDataSource;
  final AppLogger _logger;

  // Index and parsed content stay in memory for the session
  Future<List<BookEntity>>? _catalogFuture;
  List<BookEntity>? _catalogSnapshot;
  Map<String, BookEntity>? _catalogById;
  List<BookEntity>? _downloadedSnapshot;
  Future<List<List<PassageEntity>>>? _quranFuture;
  List<List<PassageEntity>>? _quranSnapshot;
  final Map<String, ParsedBookEntity> _parsedBooks = {};
  final Map<String, Future<Result<ParsedBookEntity>>> _contentFutures = {};
  final Map<String, Map<int, String>> _tafsirCache = {};
  final Map<String, List<PassageEntity>> _hadithCache = {};

  // Loads the bundled index once per session
  Future<List<BookEntity>> _catalog() async {
    final snapshot = _catalogSnapshot;
    if (snapshot != null) return snapshot;
    try {
      final catalog = await (_catalogFuture ??= _catalogDataSource
          .loadCatalog());
      _catalogSnapshot = catalog;
      _catalogById = <String, BookEntity>{
        for (final book in catalog) book.id: book,
      };
      return catalog;
    } on Object {
      _catalogFuture = null;
      rethrow;
    }
  }

  // Loads categories with live counts
  @override
  Future<Result<List<MaktabaCategoryEntity>>> getCategories() async {
    try {
      final catalog = await _catalog();
      final settings = _settingsDataSource.read();
      final counts = <String, int>{};
      for (final book in catalog) {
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
      _logger.error(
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
  @override
  Future<Result<List<BookEntity>>> getBooks(String categoryKey) async {
    try {
      final catalog = await _catalog();
      final settings = _settingsDataSource.read();
      final books = <BookEntity>[
        if (categoryKey == 'hadith')
          for (final source in maktabaHadithSources) _hadithBook(source),
        if (categoryKey == 'tafsir')
          for (final source in maktabaTafsirSources) _tafsirBook(source),
        for (final book in catalog)
          if (book.categoryKey == categoryKey &&
              !(settings.hideShia && book.isShia))
            book,
      ];
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getBooks failed for $categoryKey',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBooksLoadError),
      );
    }
  }

  // Searches the whole index by title or author
  @override
  Future<Result<List<BookEntity>>> searchBooks(String query) async {
    try {
      final tokens = maktabaSearchTokens(query);
      if (tokens.isEmpty) return const Result.success(<BookEntity>[]);

      final catalog = await _catalog();
      final settings = _settingsDataSource.read();
      final results = <BookEntity>[];
      final pool = <BookEntity>[
        for (final source in maktabaHadithSources) _hadithBook(source),
        for (final source in maktabaTafsirSources) _tafsirBook(source),
        for (final book in catalog)
          if (!(settings.hideShia && book.isShia)) book,
      ];

      for (final book in pool) {
        if (!tokens.every(book.normalized.contains)) continue;
        results.add(book);
        if (results.length >= MaktabaConstants.searchLimit) break;
      }
      return Result.success(results);
    } on Object catch (error, stackTrace) {
      _logger.error(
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
  @override
  Future<Result<BookEntity>> findBook(String id) async {
    try {
      final book = await _bookById(id);
      if (book != null) return Result.success(book);
      return const Result.failure(
        GeneralFailure(message: AppStrings.maktabaNoBooks),
      );
    } on Object catch (error, stackTrace) {
      _logger.error(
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
  @override
  BookEntity? bookSnapshot(String id) {
    for (final source in maktabaHadithSources) {
      if (source.edition == id) return _hadithBook(source);
    }
    for (final source in maktabaTafsirSources) {
      if (source.id == id) return _tafsirBook(source);
    }
    return _catalogById?[id];
  }

  // Most recently opened books, newest first
  @override
  Future<Result<List<BookEntity>>> getRecentBooks() async {
    try {
      final ids = _recentDataSource.readIds();
      if (ids.isEmpty) return const Result.success(<BookEntity>[]);
      final settings = _settingsDataSource.read();
      final books = <BookEntity>[];
      for (final id in ids) {
        final book = await _bookById(id);
        if (book == null) continue;
        if (settings.hideShia && book.isShia) continue;
        books.add(book);
      }
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getRecentBooks failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Books whose text is saved on the device, newest download first; ids that
  // no longer resolve (an old index) are skipped.
  @override
  Future<Result<List<BookEntity>>> getDownloadedBooks() async {
    try {
      final ids = _downloadedDataSource.readIds();
      if (ids.isEmpty) {
        _downloadedSnapshot = <BookEntity>[];
        return const Result.success(<BookEntity>[]);
      }
      final books = <BookEntity>[];
      for (final id in ids) {
        final book = await _bookById(id);
        if (book != null) books.add(book);
      }
      _downloadedSnapshot = books;
      return Result.success(books);
    } on Object catch (error, stackTrace) {
      _logger.error(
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
  @override
  List<BookEntity>? downloadedBooksSnapshot() {
    final cached = _downloadedSnapshot;
    if (cached != null) return cached;
    final catalog = _catalogSnapshot;
    if (catalog == null) return null;
    try {
      final ids = _downloadedDataSource.readIds();
      if (ids.isEmpty) return _downloadedSnapshot = <BookEntity>[];
      final byId = <String, BookEntity>{
        for (final source in maktabaHadithSources)
          source.edition: _hadithBook(source),
        for (final source in maktabaTafsirSources)
          source.id: _tafsirBook(source),
        for (final book in catalog) book.id: book,
      };
      return _downloadedSnapshot = <BookEntity>[
        for (final id in ids) ?byId[id],
      ];
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: downloadedBooksSnapshot failed',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  // Records a book as opened, moving it to the front of the recent list
  @override
  Future<Result<void>> markBookOpened(String id) async {
    try {
      final ids = _recentDataSource.readIds()..remove(id);
      ids.insert(0, id);
      if (ids.length > AppConstants.maktabaRecentBooksStoredLimit) {
        ids.removeRange(
          AppConstants.maktabaRecentBooksStoredLimit,
          ids.length,
        );
      }
      await _recentDataSource.writeIds(ids);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: markBookOpened failed for $id',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Shared lookup for findBook and the recent list: sources first, then the
  // bundled index; null when the id no longer resolves.
  Future<BookEntity?> _bookById(String id) async {
    final snapshot = bookSnapshot(id);
    if (snapshot != null) return snapshot;
    final catalog = await _catalog();
    for (final book in catalog) {
      if (book.id == id) return book;
    }
    return null;
  }

  // Reads and parses a full OpenITI book: the saved text when it exists,
  // otherwise a fresh online fetch that is not stored on the device
  @override
  Future<Result<ParsedBookEntity>> getBookContent(BookEntity book) {
    final cached = _parsedBooks[book.id];
    if (cached != null) return Future.value(Result.success(cached));

    // A details page prefetch and the reader can ask at the same time; both
    // await one parse instead of decoding the same book twice.
    final pending = _contentFutures[book.id];
    if (pending != null) return pending;
    final future = _loadBookContent(book);
    _contentFutures[book.id] = future;
    return future.whenComplete(() => _contentFutures.remove(book.id));
  }

  Future<Result<ParsedBookEntity>> _loadBookContent(BookEntity book) async {
    try {
      if (book.kind != BookKind.openiti) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.maktabaNoContent),
        );
      }
      final text = await _loadText(
        MaktabaConstants.openitiUrl(book.reference),
        persist: false,
      );
      final parsed = await compute(parseMaktabaOpeniti, text);
      _parsedBooks[book.id] = parsed;
      return Result.success(parsed);
    } on Object catch (error, stackTrace) {
      return _downloadFailure(
        'MaktabaRepository: getBookContent failed for ${book.id}',
        error,
        stackTrace,
      );
    }
  }

  // Parsed content already in memory, so a returning reader can render its
  // first frame without an async read.
  @override
  ParsedBookEntity? bookContentSnapshot(BookEntity book) =>
      _parsedBooks[book.id];

  // Downloads and saves a book for offline reading. OpenITI is one file;
  // hadith collections and tafsirs are made of one file per section/surah.
  @override
  Future<Result<void>> downloadBook(BookEntity book) async {
    try {
      await _downloadAll(_bookUrls(book));
      await _rememberDownload(book.id);
      _addToDownloadedSnapshot(book);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      return _downloadFailure(
        'MaktabaRepository: downloadBook failed for ${book.id}',
        error,
        stackTrace,
      );
    }
  }

  // Whether every file of a book is saved on the device
  @override
  Future<Result<bool>> isBookDownloaded(BookEntity book) async {
    try {
      final urls = _bookUrls(book).toList();
      if (urls.isEmpty) return const Result.success(false);
      for (final url in urls) {
        if (!await _cacheDataSource.hasText(url)) {
          return const Result.success(false);
        }
      }
      return const Result.success(true);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: isBookDownloaded failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.success(false);
    }
  }

  // The saved id list is the synchronous record of finished downloads
  @override
  bool isBookDownloadedSnapshot(BookEntity book) {
    try {
      return _downloadedDataSource.readIds().contains(book.id);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: isBookDownloadedSnapshot failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  // Removes the saved files of one book; the session copies go with them so
  // the next read fetches online again
  @override
  Future<Result<void>> deleteBookDownload(BookEntity book) async {
    try {
      // The Quran file is shared by every tafsir, so it only goes when the
      // last downloaded tafsir is removed.
      final keepQuran =
          book.kind == BookKind.tafsir && _hasOtherDownloadedTafsir(book.id);
      for (final url in _bookUrls(book)) {
        if (keepQuran && url == MaktabaConstants.quranUrl) continue;
        await _cacheDataSource.deleteText(url);
      }
      await _forgetDownload(book.id);
      _removeFromDownloadedSnapshot(book.id);
      _parsedBooks.remove(book.id);
      _hadithCache.removeWhere(
        (key, _) => key.startsWith('${book.reference}/'),
      );
      _tafsirCache.removeWhere(
        (key, _) => key.startsWith('${book.reference}/'),
      );
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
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
  Future<void> _rememberDownload(String id) async {
    final ids = _downloadedDataSource.readIds()..remove(id);
    ids.insert(0, id);
    await _downloadedDataSource.writeIds(ids);
  }

  // Drops a book from «كتبي» once its saved text is gone
  Future<void> _forgetDownload(String id) async {
    final ids = _downloadedDataSource.readIds();
    if (!ids.contains(id)) return;
    ids.remove(id);
    await _downloadedDataSource.writeIds(ids);
  }

  // Keeps the synchronous «كتبي» list in step with a finished download
  void _addToDownloadedSnapshot(BookEntity book) {
    final current = _downloadedSnapshot;
    if (current == null) return;
    _downloadedSnapshot = <BookEntity>[
      book,
      ...current.where((item) => item.id != book.id),
    ];
  }

  // Keeps the synchronous «كتبي» list in step with a deleted download
  void _removeFromDownloadedSnapshot(String id) {
    final current = _downloadedSnapshot;
    if (current == null) return;
    _downloadedSnapshot = <BookEntity>[
      ...current.where((item) => item.id != id),
    ];
  }

  // Source URLs that make up a book
  Iterable<String> _bookUrls(BookEntity book) sync* {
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

  // True when a tafsir other than [id] is still downloaded and needs the
  // shared Quran file
  bool _hasOtherDownloadedTafsir(String id) {
    for (final otherId in _downloadedDataSource.readIds()) {
      if (otherId == id) continue;
      if (bookSnapshot(otherId)?.kind == BookKind.tafsir) return true;
    }
    return false;
  }

  // Downloads files in small batches so a whole tafsir stays reasonably quick
  Future<void> _downloadAll(Iterable<String> urls) async {
    // Files are fetched one part at a time: a large text is split into byte
    // ranges, and a collection of files (hadith sections, tafsir surahs) is
    // saved sequentially instead of filling the network with every request.
    for (final url in urls) {
      final cached = await _cacheDataSource.readText(url);
      if (cached != null) continue;
      await _downloadInParts(url);
    }
  }

  Future<void> _downloadInParts(String url) async {
    final useJsDelivr = _settingsDataSource.read().useJsDelivr;
    final bytes = BytesBuilder(copy: false);
    var start = 0;
    while (true) {
      final chunk = await _remoteDataSource.fetchChunk(
        url,
        start: start,
        end: start + MaktabaConstants.downloadChunkBytes - 1,
        useJsDelivr: useJsDelivr,
      );
      bytes.add(chunk.bytes);
      // A mirror may ignore Range and return the whole file at once; stop as
      // soon as the last byte arrived (or the server sent nothing usable).
      if (!chunk.partial || chunk.bytes.isEmpty) break;
      final total = chunk.totalBytes;
      if (total != null && start + chunk.bytes.length >= total) break;
      start += chunk.bytes.length;
    }
    await _cacheDataSource.writeText(url, utf8.decode(bytes.takeBytes()));
  }

  // Last reading position of a book, or null when it was never opened
  @override
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  ) async {
    try {
      return Result.success(_readingPositionDataSource.read(key));
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getReadingPosition failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Reading positions live in local storage and can be read synchronously
  @override
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key) {
    try {
      return _readingPositionDataSource.read(key);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: readingPositionSnapshot failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  // Persists the reading position of one book
  @override
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  ) async {
    try {
      await _readingPositionDataSource.write(key, position);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: saveReadingPosition failed for $key',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Lists the sections of a hadith collection
  @override
  Future<Result<List<HadithSectionEntity>>> getHadithSections(
    BookEntity book,
  ) async {
    try {
      return Result.success(hadithSectionsSnapshot(book)!);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getHadithSections failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaBooksLoadError),
      );
    }
  }

  // The section list comes from a bundled constant, so it needs no I/O
  @override
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book) {
    try {
      final sections = maktabaHadithSections[book.reference] ?? const {};
      final numbers = sections.keys.toList()..sort();
      return <HadithSectionEntity>[
        for (final number in numbers)
          HadithSectionEntity(number: number, title: sections[number] ?? ''),
      ];
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: hadithSectionsSnapshot failed for ${book.id}',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  // Downloads and parses one hadith section
  @override
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number,
  ) async {
    final cacheKey = '${book.reference}/$number';
    try {
      final cached = _hadithCache[cacheKey];
      if (cached != null) return Result.success(cached);

      final text = await _loadText(
        MaktabaConstants.hadithSectionUrl(book.reference, number),
        persist: false,
      );
      final name = maktabaHadithSections[book.reference]?[number] ?? '';
      final passages = parseMaktabaHadithSection(text, name);
      _hadithCache[cacheKey] = passages;
      return Result.success(passages);
    } on Object catch (error, stackTrace) {
      return _downloadFailure(
        'MaktabaRepository: getHadithSection failed for $cacheKey',
        error,
        stackTrace,
      );
    }
  }

  // Parsed section already in memory, so a repeated open is instant
  @override
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number) =>
      _hadithCache['${book.reference}/$number'];

  // Downloads and parses one tafsir surah
  @override
  Future<Result<Map<int, String>>> getTafsirSurah(
    String slug,
    int surah,
  ) async {
    final cacheKey = '$slug/$surah';
    try {
      final cached = _tafsirCache[cacheKey];
      if (cached != null) return Result.success(cached);

      final text = await _loadText(
        MaktabaConstants.tafsirUrl(slug, surah),
        persist: false,
      );
      final tafsir = parseMaktabaTafsirSurah(text);
      _tafsirCache[cacheKey] = tafsir;
      return Result.success(tafsir);
    } on Object catch (error, stackTrace) {
      return _downloadFailure(
        'MaktabaRepository: getTafsirSurah failed for $cacheKey',
        error,
        stackTrace,
      );
    }
  }

  // Parsed tafsir already in memory, so a repeated open is instant
  @override
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah) =>
      _tafsirCache['$slug/$surah'];

  // Loads one Quran surah as supporting data for a tafsir
  @override
  Future<Result<List<PassageEntity>>> getQuranSurah(int number) async {
    try {
      final quran = await _quran();
      if (number < 1 || number > quran.length) {
        return const Result.failure(
          GeneralFailure(message: AppStrings.maktabaNoContent),
        );
      }
      return Result.success(quran[number - 1]);
    } on Object catch (error, stackTrace) {
      return _downloadFailure(
        'MaktabaRepository: getQuranSurah failed for $number',
        error,
        stackTrace,
      );
    }
  }

  // Parsed Quran surah already in memory, or null before the text loads
  @override
  List<PassageEntity>? quranSurahSnapshot(int number) {
    final quran = _quranSnapshot;
    if (quran == null || number < 1 || number > quran.length) return null;
    return quran[number - 1];
  }

  // Reads the saved library settings
  @override
  Future<Result<MaktabaSettingsEntity>> getSettings() async {
    try {
      return Result.success(_settingsDataSource.read());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaSettingsLoadError),
      );
    }
  }

  // Persists the library settings
  @override
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings) async {
    try {
      await _settingsDataSource.write(settings);
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: updateSettings failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaSettingsSaveError),
      );
    }
  }

  // Total size of the downloaded texts in megabytes
  @override
  Future<Result<double>> getCacheSizeMegabytes() async {
    try {
      return Result.success(await _cacheDataSource.sizeMegabytes());
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: getCacheSizeMegabytes failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaLoadError),
      );
    }
  }

  // Deletes every downloaded text
  @override
  Future<Result<void>> clearCache() async {
    try {
      await _cacheDataSource.clear();
      await _downloadedDataSource.writeIds(<String>[]);
      _downloadedSnapshot = <BookEntity>[];
      _parsedBooks.clear();
      _tafsirCache.clear();
      _hadithCache.clear();
      _quranFuture = null;
      _quranSnapshot = null;
      return const Result.success(null);
    } on Object catch (error, stackTrace) {
      _logger.error(
        'MaktabaRepository: clearCache failed',
        error: error,
        stackTrace: stackTrace,
      );
      return const Result.failure(
        CacheFailure(message: AppStrings.maktabaClearCacheError),
      );
    }
  }

  // Loads the Quran once, then reuses it for every tafsir
  Future<List<List<PassageEntity>>> _quran() async {
    try {
      return await (_quranFuture ??= _loadQuran());
    } on Object {
      _quranFuture = null;
      rethrow;
    }
  }

  Future<List<List<PassageEntity>>> _loadQuran() async {
    final text = await _loadText(MaktabaConstants.quranUrl, persist: false);
    final parsed = await compute(parseMaktabaQuran, text);
    _quranSnapshot = parsed;
    return parsed;
  }

  // Reads from the device cache, otherwise downloads the text; only an
  // explicit download stores it on the device (persist: true)
  Future<String> _loadText(String url, {required bool persist}) async {
    final cached = await _cacheDataSource.readText(url);
    if (cached != null) return cached;
    final settings = _settingsDataSource.read();
    final text = await _remoteDataSource.fetchText(
      url,
      useJsDelivr: settings.useJsDelivr,
    );
    if (persist) await _cacheDataSource.writeText(url, text);
    return text;
  }

  // Converts a download failure into a user-facing failure
  Result<T> _downloadFailure<T>(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    _logger.error(message, error: error, stackTrace: stackTrace);
    if (error is MaktabaDownloadException) {
      return const Result.failure(
        NetworkFailure(message: AppStrings.maktabaDownloadError),
      );
    }
    return const Result.failure(
      CacheFailure(message: AppStrings.maktabaDownloadError),
    );
  }

  // Maps an open hadith source to a book
  BookEntity _hadithBook(MaktabaHadithSource source) => BookEntity(
    id: source.edition,
    title: source.title,
    author: source.author,
    categoryKey: 'hadith',
    kind: BookKind.hadith,
    reference: source.edition,
    source: 'fawazahmed0/hadith-api',
    license: 'مفتوح المصدر (Unlicense)',
    normalized: normalizeMaktabaText('${source.title} ${source.author}'),
  );

  // Maps an open tafsir source to a book
  BookEntity _tafsirBook(MaktabaTafsirSource source) => BookEntity(
    id: source.id,
    title: source.title,
    author: '',
    categoryKey: 'tafsir',
    kind: BookKind.tafsir,
    reference: source.slug,
    source: 'spa5k/tafsir_api',
    license: 'مفتوح المصدر (MIT)',
    normalized: normalizeMaktabaText(source.title),
  );
}
