import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/book_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/repositories/maktaba_repository.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_recent_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_continue_reading/maktaba_continue_reading_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';

// A hadith collection: its sections come from a bundled list, so a test never
// needs the network or an isolate.
BookEntity hadithBook({String id = 'ara-bukhari'}) => BookEntity(
  id: id,
  title: 'صحيح البخاري',
  author: 'البخاري',
  categoryKey: 'hadith',
  kind: BookKind.hadith,
  reference: id,
  source: 'مصدر حديث مفتوح المصدر',
  license: 'رخصة مفتوحة المصدر',
  authorDeathYear: 256,
  normalized: 'صحيح البخاري البخاري',
);

BookEntity openitiBook({String id = 'book-1'}) => BookEntity(
  id: id,
  title: 'كتاب التوحيد',
  author: 'ابن عبد الوهاب',
  categoryKey: 'aqeedah',
  kind: BookKind.openiti,
  reference: 'data/book-1/book-1.Thaqafa/book-1',
  source: 'نص عربي مفتوح المصدر',
  license: 'رخصة مفتوحة المصدر',
  authorDeathYear: 1206,
  normalized: 'كتاب التوحيد ابن عبد الوهاب',
);

const List<HadithSectionEntity> hadithSections = <HadithSectionEntity>[
  HadithSectionEntity(number: 1, title: 'بدء الوحي'),
  HadithSectionEntity(number: 2, title: 'الإيمان'),
];

ParsedBookEntity openitiContent() => const ParsedBookEntity(
  passages: <PassageEntity>[
    PassageEntity(
      section: 'كتاب التوحيد',
      reference: '1:1',
      text: 'هذا أول الباب.',
    ),
    PassageEntity(section: 'كتاب التوحيد', reference: '1:2', text: 'ثم بقية.'),
    PassageEntity(section: 'باب فضل التوحيد', reference: '1:3', text: 'نص.'),
  ],
  sections: <BookSectionEntity>[
    BookSectionEntity(name: 'كتاب التوحيد', count: 2),
    BookSectionEntity(name: 'باب فضل التوحيد', count: 1),
  ],
);

// In-memory repository with switchable failures and call counters.
class FakeMaktabaRepository implements MaktabaRepository {
  FakeMaktabaRepository({
    List<BookEntity>? books,
    List<BookEntity>? recent,
    List<MaktabaBookmarkEntity>? bookmarks,
  }) : books = books ?? <BookEntity>[hadithBook(), openitiBook()],
       recent = recent ?? <BookEntity>[],
       bookmarks = bookmarks ?? <MaktabaBookmarkEntity>[];

  List<BookEntity> books;
  List<BookEntity> recent;
  List<MaktabaBookmarkEntity> bookmarks;
  final Map<String, MaktabaReadingPositionEntity> positions = {};
  MaktabaSettingsEntity settings = const MaktabaSettingsEntity();

  bool failCatalog = false;
  bool failContent = false;
  bool failSection = false;
  bool failBookmarks = false;

  int categoryCalls = 0;
  int booksCalls = 0;
  int recentCalls = 0;
  int contentCalls = 0;
  int sectionCalls = 0;
  int bookmarkSaveCalls = 0;
  int bookmarkRemoveCalls = 0;
  int markOpenedCalls = 0;
  int removeRecentCalls = 0;
  String? lastCategoryKey;
  CancelToken? lastCancelToken;

  @override
  Future<Result<List<MaktabaCategoryEntity>>> getCategories() async {
    categoryCalls++;
    if (failCatalog) {
      return const FailureResult(UnknownFailure(message: 'catalog failed'));
    }
    final counts = <String, int>{};
    for (final book in books) {
      counts[book.categoryKey] = (counts[book.categoryKey] ?? 0) + 1;
    }
    return Success(<MaktabaCategoryEntity>[
      for (final entry in counts.entries)
        MaktabaCategoryEntity(category: entry.key, count: entry.value),
    ]);
  }

  @override
  Future<Result<List<BookEntity>>> getBooks({String? categoryKey}) async {
    booksCalls++;
    lastCategoryKey = categoryKey;
    if (failCatalog) {
      return const FailureResult(UnknownFailure(message: 'books failed'));
    }
    return Success(
      books
          .where(
            (book) => categoryKey == null || book.categoryKey == categoryKey,
          )
          .toList(),
    );
  }

  @override
  Future<Result<BookEntity>> findBook(String id) async {
    final book = bookSnapshot(id);
    if (book != null) return Success(book);
    return const FailureResult(GeneralFailure(message: 'missing book'));
  }

  @override
  BookEntity? bookSnapshot(String id) {
    for (final book in books) {
      if (book.id == id) return book;
    }
    return null;
  }

  @override
  Future<Result<List<BookEntity>>> getRecentBooks() async {
    recentCalls++;
    return Success(List<BookEntity>.of(recent));
  }

  @override
  List<BookEntity>? recentBooksSnapshot() => recent;

  @override
  Future<Result<void>> markBookOpened(String id) async {
    markOpenedCalls++;
    final book = bookSnapshot(id);
    if (book != null) {
      recent
        ..removeWhere((item) => item.id == id)
        ..insert(0, book);
    }
    return const Success(null);
  }

  @override
  Future<Result<void>> removeRecentBook(String id) async {
    removeRecentCalls++;
    recent.removeWhere((book) => book.id == id);
    return const Success(null);
  }

  @override
  Future<Result<ParsedBookEntity>> getBookContent(
    BookEntity book, {
    CancelToken? cancelToken,
  }) async {
    contentCalls++;
    lastCancelToken = cancelToken;
    if (failContent) {
      return const FailureResult(
        NetworkFailure(message: 'لا يوجد اتصال بالإنترنت'),
      );
    }
    return Success(openitiContent());
  }

  @override
  ParsedBookEntity? bookContentSnapshot(BookEntity book) => null;

  @override
  Future<Result<MaktabaReadingPositionEntity?>> getReadingPosition(
    String key,
  ) async => Success(positions[key]);

  @override
  MaktabaReadingPositionEntity? readingPositionSnapshot(String key) =>
      positions[key];

  @override
  Future<Result<void>> saveReadingPosition(
    String key,
    MaktabaReadingPositionEntity position,
  ) async {
    positions[key] = position;
    return const Success(null);
  }

  @override
  Future<Result<List<HadithSectionEntity>>> getHadithSections(
    BookEntity book,
  ) async => const Success(hadithSections);

  @override
  List<HadithSectionEntity>? hadithSectionsSnapshot(BookEntity book) =>
      hadithSections;

  @override
  Future<Result<List<PassageEntity>>> getHadithSection(
    BookEntity book,
    int number, {
    CancelToken? cancelToken,
  }) async {
    sectionCalls++;
    lastCancelToken = cancelToken;
    if (failSection) {
      return const FailureResult(
        NetworkFailure(message: 'لا يوجد اتصال بالإنترنت'),
      );
    }
    return Success(<PassageEntity>[
      PassageEntity(
        section: number == 1 ? 'بدء الوحي' : 'الإيمان',
        reference: '$number',
        text: 'حديث رقم $number',
      ),
    ]);
  }

  @override
  List<PassageEntity>? hadithSectionSnapshot(BookEntity book, int number) =>
      null;

  @override
  Future<Result<MaktabaSettingsEntity>> getSettings() async =>
      Success(settings);

  @override
  Future<Result<void>> updateSettings(MaktabaSettingsEntity next) async {
    settings = next;
    return const Success(null);
  }

  @override
  Future<Result<List<MaktabaBookmarkEntity>>> getBookmarks() async {
    if (failBookmarks) {
      return const FailureResult(UnknownFailure(message: 'bookmarks failed'));
    }
    return Success(List<MaktabaBookmarkEntity>.of(bookmarks));
  }

  @override
  List<MaktabaBookmarkEntity>? bookmarksSnapshot() => bookmarks;

  @override
  Future<Result<void>> saveBookmark(MaktabaBookmarkEntity bookmark) async {
    bookmarkSaveCalls++;
    bookmarks
      ..removeWhere((item) => item.key == bookmark.key)
      ..add(bookmark);
    return const Success(null);
  }

  @override
  Future<Result<void>> removeBookmark(String key) async {
    bookmarkRemoveCalls++;
    bookmarks.removeWhere((item) => item.key == key);
    return const Success(null);
  }
}

// Registers the feature the way the app does, with the fake repository in
// place of the real one, so widget tests exercise the production cubits.
void registerMaktabaTestDependencies(FakeMaktabaRepository repository) {
  final sl = GetIt.instance;
  sl.reset();
  sl
    ..registerSingleton<MaktabaRepository>(repository)
    ..registerLazySingleton<GetMaktabaCategoriesUseCase>(
      () => GetMaktabaCategoriesUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBooksUseCase>(
      () => GetMaktabaBooksUseCase(sl()),
    )
    ..registerLazySingleton<FindMaktabaBookUseCase>(
      () => FindMaktabaBookUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaRecentBooksUseCase>(
      () => GetMaktabaRecentBooksUseCase(sl()),
    )
    ..registerLazySingleton<MarkMaktabaBookOpenedUseCase>(
      () => MarkMaktabaBookOpenedUseCase(sl()),
    )
    ..registerLazySingleton<RemoveMaktabaRecentBookUseCase>(
      () => RemoveMaktabaRecentBookUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBookContentUseCase>(
      () => GetMaktabaBookContentUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaHadithSectionsUseCase>(
      () => GetMaktabaHadithSectionsUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaHadithSectionUseCase>(
      () => GetMaktabaHadithSectionUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaReadingPositionUseCase>(
      () => GetMaktabaReadingPositionUseCase(sl()),
    )
    ..registerLazySingleton<SaveMaktabaReadingPositionUseCase>(
      () => SaveMaktabaReadingPositionUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaSettingsUseCase>(
      () => GetMaktabaSettingsUseCase(sl()),
    )
    ..registerLazySingleton<UpdateMaktabaSettingsUseCase>(
      () => UpdateMaktabaSettingsUseCase(sl()),
    )
    ..registerLazySingleton<GetMaktabaBookmarksUseCase>(
      () => GetMaktabaBookmarksUseCase(sl()),
    )
    ..registerLazySingleton<SaveMaktabaBookmarkUseCase>(
      () => SaveMaktabaBookmarkUseCase(sl()),
    )
    ..registerLazySingleton<RemoveMaktabaBookmarkUseCase>(
      () => RemoveMaktabaBookmarkUseCase(sl()),
    )
    ..registerFactory<MaktabaBooksCubit>(
      () => MaktabaBooksCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaContinueReadingCubit>(
      () => MaktabaContinueReadingCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaReaderCubit>(
      () => MaktabaReaderCubit(
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
        sl(),
      ),
    )
    ..registerFactory<MaktabaBookmarksCubit>(
      () => MaktabaBookmarksCubit(sl(), sl(), sl(), sl()),
    )
    ..registerFactory<MaktabaBookDetailsCubit>(
      () => MaktabaBookDetailsCubit(sl(), sl(), sl(), sl()),
    );
}

// Catalog data source that answers from memory, for the repository tests.
class FakeCatalogDataSource implements MaktabaCatalogDataSource {
  FakeCatalogDataSource(this.books);

  final List<BookEntity> books;
  int calls = 0;

  @override
  Future<List<BookEntity>> loadCatalog() async {
    calls++;
    return books;
  }
}

// Remote data source with a call counter, a configurable answer and a body
// that honours cancellation.
class FakeRemoteDataSource implements MaktabaRemoteDataSource {
  FakeRemoteDataSource({this.text = '', this.failStatus});

  String text;
  int? failStatus;
  int calls = 0;
  bool isCancelled = false;
  final List<String> urls = <String>[];

  @override
  Future<String> fetchText(
    String url, {
    required bool useJsDelivr,
    CancelToken? cancelToken,
  }) async {
    calls++;
    urls.add(url);
    if (failStatus != null) throw MaktabaFetchException(failStatus!);
    if (cancelToken != null) {
      cancelToken.whenCancel.then((_) => isCancelled = true);
    }
    return text;
  }
}
