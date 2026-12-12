import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/utils/app_logger.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_bookmark_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_impl.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

import '../../helpers/maktaba_test_doubles.dart';

class _FakeRecent implements MaktabaRecentDataSource {
  List<String> ids = <String>[];
  int writes = 0;

  @override
  List<String> readIds() => List<String>.of(ids);

  @override
  Future<void> writeIds(List<String> next) async {
    writes++;
    ids = List<String>.of(next);
  }
}

class _FakePositions implements MaktabaReadingPositionDataSource {
  final Map<String, MaktabaReadingPositionEntity> values = {};

  @override
  MaktabaReadingPositionEntity? read(String key) => values[key];

  @override
  Future<void> write(String key, MaktabaReadingPositionEntity position) async {
    values[key] = position;
  }
}

class _FakeSettings implements MaktabaSettingsDataSource {
  MaktabaSettingsEntity value = const MaktabaSettingsEntity();

  @override
  MaktabaSettingsEntity read() => value;

  @override
  Future<void> write(MaktabaSettingsEntity settings) async => value = settings;
}

class _FakeBookmarks implements MaktabaBookmarkDataSource {
  List<MaktabaBookmarkEntity> values = <MaktabaBookmarkEntity>[];

  @override
  List<MaktabaBookmarkEntity> read() => List<MaktabaBookmarkEntity>.of(values);

  @override
  Future<void> write(List<MaktabaBookmarkEntity> bookmarks) async =>
      values = List<MaktabaBookmarkEntity>.of(bookmarks);
}

void main() {
  late FakeCatalogDataSource catalog;
  late FakeRemoteDataSource remote;
  late _FakeRecent recent;
  late _FakePositions positions;
  late _FakeSettings settings;
  late _FakeBookmarks bookmarks;
  late MaktabaRepositoryImpl repository;

  MaktabaRepositoryImpl build() => MaktabaRepositoryImpl(
    catalogDataSource: catalog,
    remoteDataSource: remote,
    settingsDataSource: settings,
    recentDataSource: recent,
    readingPositionDataSource: positions,
    bookmarkDataSource: bookmarks,
    logger: const AppLogger(),
  );

  setUp(() {
    catalog = FakeCatalogDataSource(<dynamic>[].cast());
    catalog = FakeCatalogDataSource([openitiBook(), hadithBook()]);
    remote = FakeRemoteDataSource();
    recent = _FakeRecent();
    positions = _FakePositions();
    settings = _FakeSettings();
    bookmarks = _FakeBookmarks();
    repository = build();
  });

  group('MaktabaRepositoryImpl index', () {
    test('loads the catalog once and counts every category', () async {
      final first = await repository.getCategories();
      final second = await repository.getCategories();

      expect(first, isA<Success<dynamic>>());
      expect(second, isA<Success<dynamic>>());
      expect(catalog.calls, 1, reason: 'the index is read once per session');
      final counts = {
        for (final category
            in (first as Success<dynamic>).data as List<dynamic>)
          (category as dynamic).category as String: category.count as int,
      };
      expect(counts['aqeedah'], 1);
      // The nine bundled hadith collections join the catalog's own hadith rows.
      expect(counts['hadith'], 1 + 9);
    });

    test('hides Shia books when the internal filter is on', () async {
      settings.value = const MaktabaSettingsEntity(hideShia: true);
      final tagged = MaktabaRepositoryImpl(
        catalogDataSource: FakeCatalogDataSource(const <BookEntity>[
          BookEntity(
            id: 'shia-book',
            title: 'كتاب',
            author: 'مؤلف',
            categoryKey: 'aqeedah',
            kind: BookKind.openiti,
            reference: 'data/x/x/x',
            source: 'مصدر',
            license: 'رخصة',
            isShia: true,
          ),
        ]),
        remoteDataSource: remote,
        settingsDataSource: settings,
        recentDataSource: recent,
        readingPositionDataSource: positions,
        bookmarkDataSource: bookmarks,
        logger: const AppLogger(),
      );

      final result = await tagged.getBooks(categoryKey: 'aqeedah');

      expect(result, isA<Success<dynamic>>());
      expect((result as Success<dynamic>).data, isEmpty);
    });

    test('returns the whole catalog when no category is named', () async {
      final result = await repository.getBooks();

      expect((result as Success<dynamic>).data, hasLength(2 + 9));
    });
  });

  group('MaktabaRepositoryImpl recent books', () {
    test('marks a book opened and keeps it first', () async {
      await repository.markBookOpened('ara-bukhari');
      await repository.markBookOpened('book-1');
      await repository.markBookOpened('ara-bukhari');

      expect(recent.ids, ['ara-bukhari', 'book-1']);
      final result = await repository.getRecentBooks();
      expect((result as Success<dynamic>).data, hasLength(2));
    });

    test('removes a started book without touching its position', () async {
      await repository.markBookOpened('book-1');
      await repository.saveReadingPosition(
        'book-1',
        const MaktabaReadingPositionEntity(offset: 4, progress: 0.5),
      );

      await repository.removeRecentBook('book-1');

      expect(recent.ids, isEmpty);
      expect(repository.readingPositionSnapshot('book-1')?.progress, 0.5);
    });
  });

  group('MaktabaRepositoryImpl content', () {
    test('parses a fetched OpenITI text', () async {
      remote.text = '#META#Header#End#\n# كتاب التوحيد\nPageV01P001\nنص.\n';

      final result = await repository.getBookContent(openitiBook());

      expect(result, isA<Success<ParsedBookEntity>>());
      expect(
        (result as Success<ParsedBookEntity>).data.passages,
        isNotEmpty,
      );
      expect(remote.calls, 1);
    });

    test('a failed fetch becomes a network failure', () async {
      remote.failStatus = 500;

      final result = await repository.getBookContent(openitiBook());

      expect(result, isA<FailureResult<ParsedBookEntity>>());
      expect(
        (result as FailureResult<ParsedBookEntity>).failure,
        isA<NetworkFailure>(),
      );
    });

    test('a cancelled fetch never reaches the parser', () async {
      final token = CancelToken()..cancel();
      remote.failStatus = 499;

      final result = await repository.getBookContent(
        openitiBook(),
        cancelToken: token,
      );

      expect(result, isA<FailureResult<ParsedBookEntity>>());
      expect(remote.calls, 1);
      expect(repository.bookContentSnapshot(openitiBook()), isNull);
    });

    test('a second request reuses the in-flight parse', () async {
      remote.text = '#META#Header#End#\n# كتاب\nPageV01P001\nنص.\n';

      final results = await Future.wait(<Future<Result<ParsedBookEntity>>>[
        repository.getBookContent(openitiBook()),
        repository.getBookContent(openitiBook()),
      ]);

      expect(results, everyElement(isA<Success<ParsedBookEntity>>()));
      expect(remote.calls, 1, reason: 'one fetch for two readers');
    });
  });

  group('MaktabaRepositoryImpl bookmarks', () {
    test('saves, replaces at the same page and removes', () async {
      const first = MaktabaBookmarkEntity(
        bookId: 'book-1',
        bookTitle: 'كتاب التوحيد',
        pageNumber: 2,
        offset: 40,
      );
      await repository.saveBookmark(first);
      await repository.saveBookmark(first);

      expect(bookmarks.values, hasLength(1));

      await repository.removeBookmark(first.key);

      expect(bookmarks.values, isEmpty);
      final result = await repository.getBookmarks();
      expect((result as Success<dynamic>).data, isEmpty);
    });
  });
}
