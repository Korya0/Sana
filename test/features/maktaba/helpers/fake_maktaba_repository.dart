import 'dart:async';

import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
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

/// A configurable in-memory repository used by the maktaba cubit and view tests.
class FakeMaktabaRepository implements MaktabaRepository {
  List<MaktabaCategoryEntity> categories = <MaktabaCategoryEntity>[];
  List<BookEntity> books = <BookEntity>[];
  List<BookEntity> searchResults = <BookEntity>[];
  BookEntity? book;
  ParsedBookEntity? content;

  /// Returned by [bookSnapshot]; null models a cold index.
  BookEntity? snapshotBook;

  /// Returned by [bookContentSnapshot]; null means the text must still load.
  ParsedBookEntity? snapshotContent;
  List<HadithSectionEntity> hadithSections = <HadithSectionEntity>[];
  List<PassageEntity> sectionPassages = <PassageEntity>[];

  /// Returned by [hadithSectionsSnapshot]; null means it must still load.
  List<HadithSectionEntity>? snapshotHadithSections;

  /// Parsed hadith sections returned by [hadithSectionSnapshot].
  Map<int, List<PassageEntity>> snapshotHadithPassages =
      <int, List<PassageEntity>>{};
  Map<int, String> tafsir = <int, String>{};
  List<PassageEntity> quran = <PassageEntity>[];

  /// Parsed tafsir surahs returned by [tafsirSurahSnapshot], keyed by
  /// `slug/surah`.
  Map<String, Map<int, String>> tafsirSnapshots = <String, Map<int, String>>{};

  /// Parsed Quran surahs returned by [quranSurahSnapshot].
  Map<int, List<PassageEntity>> quranSnapshots = <int, List<PassageEntity>>{};
  MaktabaSettingsEntity settings = const MaktabaSettingsEntity();
  double cacheSize = 0;
  List<BookEntity> recentBooks = <BookEntity>[];
  List<BookEntity> downloadedBooks = <BookEntity>[];

  /// Returned by [downloadedBooksSnapshot]; null models a cold index.
  List<BookEntity>? downloadedSnapshot;

  /// When set, [getDownloadedBooks] waits for it instead of returning at once.
  Completer<Result<List<BookEntity>>>? downloadedCompleter;
  List<String> markedOpenedIds = <String>[];

  /// Downloaded book ids, backing `isBookDownloaded` and the delete action.
  final Set<String> downloadedIds = <String>{};

  /// Stored reading positions keyed by book id or `tafsir:$slug`.
  final Map<String, MaktabaReadingPositionEntity> positions =
      <String, MaktabaReadingPositionEntity>{};

  Failure? failure;
  Failure? quranFailure;
  Failure? tafsirFailure;
  bool settingsWriteFails = false;
  bool clearCacheFails = false;
  bool cacheSizeFails = false;
  bool recentFails = false;
  bool downloadFails = false;
  bool deleteFails = false;
  bool positionFails = false;

  /// Replaces the default search result so tests can control completion order.
  Future<Result<List<BookEntity>>> Function(String query)? onSearch;

  int loadContentCalls = 0;
  int hadithSectionCalls = 0;
  int quranCalls = 0;
  int categoriesCalls = 0;
  int downloadCalls = 0;

  Result<T> _ok<T>(T value) =>
      failure == null ? Success(value) : FailureResult<T>(failure!);

  @override
  Future<Result<List<MaktabaCategoryEntity>>> getCategories() async {
    categoriesCalls++;
    return _ok(categories);
  }

  @override
  Future<Result<List<BookEntity>>> getBooks(String categoryKey) async =>
      _ok(books);

  @override
  Future<Result<List<BookEntity>>> searchBooks(String query) async =>
      onSearch != null ? onSearch!(query) : _ok(searchResults);

  @override
  Future<Result<BookEntity>> findBook(String id) async {
    if (failure != null) return FailureResult(failure!);
    final target = book;
    if (target == null) {
      return const FailureResult(GeneralFailure(message: 'missing'));
    }
    return Success(target);
  }

  @override
  BookEntity? bookSnapshot(String id) => snapshotBook;

  @override
  Future<Result<List<BookEntity>>> getRecentBooks() async {
    if (recentFails) {
      return const FailureResult(CacheFailure(message: 'recent failed'));
    }
    return Success(recentBooks);
  }

  @override
  Future<Result<List<BookEntity>>> getDownloadedBooks() async =>
      downloadedCompleter?.future ?? _ok(downloadedBooks);

  @override
  List<BookEntity>? downloadedBooksSnapshot() => downloadedSnapshot;

  @override
  Future<Result<void>> markBookOpened(String id) async {
    markedOpenedIds.add(id);
    return const Success(null);
  }

  @override
  Future<Result<ParsedBookEntity>> getBookContent(BookEntity book) async {
    loadContentCalls++;
    final value = content;
    if (value == null) {
      return const FailureResult(GeneralFailure(message: 'no content'));
    }
    return _ok(value);
  }

  @override
  ParsedBookEntity? bookContentSnapshot(BookEntity book) => snapshotContent;

  @override
  Future<Result<List<HadithSectionEntity>>> getHadithSections(
    BookEntity book,
  ) async => _ok(hadithSections);

  @override
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book) =>
      snapshotHadithSections;

  @override
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number,
  ) async {
    hadithSectionCalls++;
    return _ok(sectionPassages);
  }

  @override
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number) =>
      snapshotHadithPassages[number];

  @override
  Future<Result<Map<int, String>>> getTafsirSurah(
    String slug,
    int surah,
  ) async {
    final error = tafsirFailure ?? failure;
    return error == null ? Success(tafsir) : FailureResult(error);
  }

  @override
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah) =>
      tafsirSnapshots['$slug/$surah'];

  @override
  Future<Result<List<PassageEntity>>> getQuranSurah(int number) async {
    quranCalls++;
    final error = quranFailure ?? failure;
    return error == null ? Success(quran) : FailureResult(error);
  }

  @override
  List<PassageEntity>? quranSurahSnapshot(int number) => quranSnapshots[number];

  @override
  Future<Result<MaktabaSettingsEntity>> getSettings() async => _ok(settings);

  @override
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings) async {
    if (settingsWriteFails) {
      return const FailureResult(CacheFailure(message: 'save failed'));
    }
    this.settings = settings;
    return const Success(null);
  }

  @override
  Future<Result<double>> getCacheSizeMegabytes() async {
    if (cacheSizeFails) {
      return const FailureResult(CacheFailure(message: 'size failed'));
    }
    return _ok(cacheSize);
  }

  @override
  Future<Result<void>> clearCache() async {
    if (clearCacheFails) {
      return const FailureResult(CacheFailure(message: 'clear failed'));
    }
    cacheSize = 0;
    downloadedIds.clear();
    downloadedBooks = <BookEntity>[];
    return const Success(null);
  }

  @override
  Future<Result<void>> downloadBook(BookEntity book) async {
    downloadCalls++;
    if (downloadFails) {
      return const FailureResult(NetworkFailure(message: 'download failed'));
    }
    downloadedIds.add(book.id);
    downloadedBooks = <BookEntity>[
      book,
      ...downloadedBooks.where((item) => item.id != book.id),
    ];
    return const Success(null);
  }

  @override
  Future<Result<bool>> isBookDownloaded(BookEntity book) async =>
      Success(downloadedIds.contains(book.id));

  @override
  bool isBookDownloadedSnapshot(BookEntity book) =>
      downloadedIds.contains(book.id);

  @override
  Future<Result<void>> deleteBookDownload(BookEntity book) async {
    if (deleteFails) {
      return const FailureResult(CacheFailure(message: 'delete failed'));
    }
    downloadedIds.remove(book.id);
    downloadedBooks = <BookEntity>[
      ...downloadedBooks.where((item) => item.id != book.id),
    ];
    return const Success(null);
  }

  @override
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  ) async {
    if (positionFails) {
      return const FailureResult(CacheFailure(message: 'position failed'));
    }
    return Success(positions[key]);
  }

  @override
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key) =>
      positionFails ? null : positions[key];

  @override
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  ) async {
    if (positionFails) {
      return const FailureResult(CacheFailure(message: 'position failed'));
    }
    positions[key] = position;
    return const Success(null);
  }
}

/// Builds a test book with a normalized index.
BookEntity testMaktabaBook({
  required String id,
  required String title,
  String author = '',
  String category = 'fiqh',
  BookKind kind = BookKind.openiti,
  String? reference,
  int sizeKb = 100,
  int deathYear = 0,
  bool isShia = false,
}) => BookEntity(
  id: id,
  title: title,
  author: author,
  categoryKey: category,
  kind: kind,
  reference: reference ?? id,
  source: 'test',
  license: 'test',
  sizeKb: sizeKb,
  authorDeathYear: deathYear,
  isShia: isShia,
  normalized: normalizeMaktabaText('$title $author'),
);

/// Builds a test passage with a normalized text.
PassageEntity testMaktabaPassage({
  required String section,
  required String reference,
  required String text,
  String? note,
}) => PassageEntity(
  section: section,
  reference: reference,
  text: text,
  note: note,
  normalized: normalizeMaktabaText(text),
);

/// Completes with [result] after the caller asks.
Future<Result<T>> delayedResult<T>(Completer<Result<T>> completer) =>
    completer.future;
