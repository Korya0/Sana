import 'package:flutter_test/flutter_test.dart';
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
import 'package:sana/features/maktaba/domain/use_cases/clear_maktaba_cache_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_cache_size_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_quran_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_tafsir_surah_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/search_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';

void main() {
  late _SpyRepository repository;

  setUp(() => repository = _SpyRepository());

  test('GetMaktabaCategoriesUseCase delegates', () async {
    final result = await GetMaktabaCategoriesUseCase(repository)();
    expect(result, isA<Success<List<MaktabaCategoryEntity>>>());
    expect(repository.categoriesCalls, 1);
  });

  test('GetMaktabaBooksUseCase passes the category', () async {
    await GetMaktabaBooksUseCase(repository)('fiqh');
    expect(repository.lastCategory, 'fiqh');
  });

  test('SearchMaktabaBooksUseCase passes the query', () async {
    await SearchMaktabaBooksUseCase(repository)('ابن كثير');
    expect(repository.lastQuery, 'ابن كثير');
  });

  test('FindMaktabaBookUseCase passes the id', () async {
    await FindMaktabaBookUseCase(repository)('fiqh.one');
    expect(repository.lastId, 'fiqh.one');
  });

  test('GetMaktabaBookContentUseCase passes the book', () async {
    await GetMaktabaBookContentUseCase(repository)(_book);
    expect(repository.lastBook, same(_book));
  });

  test('GetMaktabaHadithSectionsUseCase passes the book', () async {
    await GetMaktabaHadithSectionsUseCase(repository)(_book);
    expect(repository.hadithSectionsCalls, 1);
  });

  test('GetMaktabaHadithSectionUseCase passes the number', () async {
    await GetMaktabaHadithSectionUseCase(repository)(_book, 3);
    expect(repository.lastSection, 3);
  });

  test('GetMaktabaTafsirSurahUseCase passes slug and surah', () async {
    await GetMaktabaTafsirSurahUseCase(repository)('slug', 2);
    expect(repository.lastSlug, 'slug');
    expect(repository.lastSurah, 2);
  });

  test('GetMaktabaQuranSurahUseCase passes the number', () async {
    await GetMaktabaQuranSurahUseCase(repository)(5);
    expect(repository.lastSurah, 5);
  });

  test('GetMaktabaSettingsUseCase delegates', () async {
    final result = await GetMaktabaSettingsUseCase(repository)();
    expect(result, isA<Success<MaktabaSettingsEntity>>());
  });

  test('UpdateMaktabaSettingsUseCase passes the settings', () async {
    await UpdateMaktabaSettingsUseCase(repository)(
      const MaktabaSettingsEntity(hideShia: true),
    );
    expect(repository.lastSettings?.hideShia, isTrue);
  });

  test('GetMaktabaCacheSizeUseCase delegates', () async {
    final result = await GetMaktabaCacheSizeUseCase(repository)();
    expect((result as Success<double>).data, 12.5);
  });

  test('ClearMaktabaCacheUseCase delegates', () async {
    final result = await ClearMaktabaCacheUseCase(repository)();
    expect(result, isA<Success<void>>());
    expect(repository.clearCalls, 1);
  });

  test('GetMaktabaRecentBooksUseCase delegates', () async {
    final result = await GetMaktabaRecentBooksUseCase(repository)();
    expect(result, isA<Success<List<BookEntity>>>());
    expect(repository.recentBooksCalls, 1);
  });

  test('GetMaktabaDownloadedBooksUseCase delegates', () async {
    final result = await GetMaktabaDownloadedBooksUseCase(repository)();
    expect(result, isA<Success<List<BookEntity>>>());
    expect(repository.downloadedBooksCalls, 1);
  });

  test('MarkMaktabaBookOpenedUseCase passes the id', () async {
    final result = await MarkMaktabaBookOpenedUseCase(repository)('fiqh.one');
    expect(result, isA<Success<void>>());
    expect(repository.lastMarkedId, 'fiqh.one');
  });

  test('DownloadMaktabaBookUseCase passes the book', () async {
    final result = await DownloadMaktabaBookUseCase(repository)(_book);
    expect(result, isA<Success<void>>());
    expect(repository.lastBook, same(_book));
  });

  test('IsMaktabaBookDownloadedUseCase passes the book', () async {
    final result = await IsMaktabaBookDownloadedUseCase(repository)(_book);
    expect((result as Success<bool>).data, isFalse);
    expect(repository.lastBook, same(_book));
  });

  test('DeleteMaktabaBookDownloadUseCase passes the book', () async {
    final result = await DeleteMaktabaBookDownloadUseCase(repository)(_book);
    expect(result, isA<Success<void>>());
    expect(repository.lastBook, same(_book));
  });

  test('GetMaktabaReadingPositionUseCase passes the key', () async {
    final result = await GetMaktabaReadingPositionUseCase(repository)(
      'tafsir:slug',
    );
    expect(result, isA<Success<MaktabaReadingPositionEntity?>>());
    expect(repository.lastId, 'tafsir:slug');
  });

  test('SaveMaktabaReadingPositionUseCase passes key and position', () async {
    const position = MaktabaReadingPositionEntity(surah: 2, offset: 40);
    final result = await SaveMaktabaReadingPositionUseCase(repository)(
      'tafsir:slug',
      position,
    );
    expect(result, isA<Success<void>>());
    expect(repository.lastId, 'tafsir:slug');
    expect(repository.lastPosition, same(position));
  });
}

const _book = BookEntity(
  id: 'fiqh.one',
  title: 'كتاب',
  author: 'مؤلف',
  categoryKey: 'fiqh',
  kind: BookKind.openiti,
  reference: 'fiqh.one',
  source: 'test',
  license: 'test',
);

class _SpyRepository implements MaktabaRepository {
  int categoriesCalls = 0;
  int hadithSectionsCalls = 0;
  int clearCalls = 0;
  int recentBooksCalls = 0;
  int downloadedBooksCalls = 0;
  String? lastCategory;
  String? lastQuery;
  String? lastId;
  String? lastSlug;
  String? lastMarkedId;
  int? lastSurah;
  int? lastSection;
  BookEntity? lastBook;
  MaktabaSettingsEntity? lastSettings;
  MaktabaReadingPositionEntity? lastPosition;

  @override
  Future<Result<List<MaktabaCategoryEntity>>> getCategories() async {
    categoriesCalls++;
    return const Success(<MaktabaCategoryEntity>[]);
  }

  @override
  Future<Result<List<BookEntity>>> getBooks(String categoryKey) async {
    lastCategory = categoryKey;
    return const Success(<BookEntity>[]);
  }

  @override
  Future<Result<List<BookEntity>>> searchBooks(String query) async {
    lastQuery = query;
    return const Success(<BookEntity>[]);
  }

  @override
  Future<Result<BookEntity>> findBook(String id) async {
    lastId = id;
    return Success(
      BookEntity(
        id: id,
        title: '',
        author: '',
        categoryKey: '',
        kind: BookKind.openiti,
        reference: id,
        source: '',
        license: '',
      ),
    );
  }

  @override
  BookEntity? bookSnapshot(String id) => null;

  @override
  Future<Result<ParsedBookEntity>> getBookContent(BookEntity book) async {
    lastBook = book;
    return const Success(
      ParsedBookEntity(passages: <PassageEntity>[], sections: []),
    );
  }

  @override
  ParsedBookEntity? bookContentSnapshot(BookEntity book) => null;

  @override
  Future<Result<List<HadithSectionEntity>>> getHadithSections(
    BookEntity book,
  ) async {
    hadithSectionsCalls++;
    return const Success(<HadithSectionEntity>[]);
  }

  @override
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book) => null;

  @override
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number,
  ) async {
    lastSection = number;
    return const Success(<PassageEntity>[]);
  }

  @override
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number) =>
      null;

  @override
  Future<Result<Map<int, String>>> getTafsirSurah(
    String slug,
    int surah,
  ) async {
    lastSlug = slug;
    lastSurah = surah;
    return const Success(<int, String>{});
  }

  @override
  Map<int, String>? tafsirSurahSnapshot(String slug, int surah) => null;

  @override
  Future<Result<List<PassageEntity>>> getQuranSurah(int number) async {
    lastSurah = number;
    return const Success(<PassageEntity>[]);
  }

  @override
  List<PassageEntity>? quranSurahSnapshot(int number) => null;

  @override
  Future<Result<MaktabaSettingsEntity>> getSettings() async =>
      const Success(MaktabaSettingsEntity());

  @override
  Future<Result<void>> updateSettings(MaktabaSettingsEntity settings) async {
    lastSettings = settings;
    return const Success(null);
  }

  @override
  Future<Result<double>> getCacheSizeMegabytes() async => const Success(12.5);

  @override
  Future<Result<void>> clearCache() async {
    clearCalls++;
    return const Success(null);
  }

  @override
  Future<Result<List<BookEntity>>> getRecentBooks() async {
    recentBooksCalls++;
    return const Success(<BookEntity>[]);
  }

  @override
  Future<Result<List<BookEntity>>> getDownloadedBooks() async {
    downloadedBooksCalls++;
    return const Success(<BookEntity>[]);
  }

  @override
  List<BookEntity>? downloadedBooksSnapshot() => null;

  @override
  Future<Result<void>> markBookOpened(String id) async {
    lastMarkedId = id;
    return const Success(null);
  }

  @override
  Future<Result<void>> downloadBook(BookEntity book) async {
    lastBook = book;
    return const Success(null);
  }

  @override
  Future<Result<bool>> isBookDownloaded(BookEntity book) async {
    lastBook = book;
    return const Success(false);
  }

  @override
  bool isBookDownloadedSnapshot(BookEntity book) => false;

  @override
  Future<Result<void>> deleteBookDownload(BookEntity book) async {
    lastBook = book;
    return const Success(null);
  }

  @override
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  ) async {
    lastId = key;
    return const Success(null);
  }

  @override
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key) => null;

  @override
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  ) async {
    lastId = key;
    lastPosition = position;
    return const Success(null);
  }
}
