import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_constants.dart';
import 'package:sana/features/maktaba/data/constants/maktaba_source_data.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_cache_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_catalog_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_downloaded_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_reading_position_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_recent_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_remote_data_source.dart';
import 'package:sana/features/maktaba/data/data_sources/maktaba_settings_data_source.dart';
import 'package:sana/features/maktaba/data/repositories/maktaba_repository_impl.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

void main() {
  group('MaktabaRepositoryImpl', () {
    late _FakeCatalog catalog;
    late _FakeRemote remote;
    late _FakeCache cache;
    late _FakeSettings settings;
    late _FakeRecent recent;
    late _FakeDownloaded downloaded;
    late _FakePositions positions;

    MaktabaRepositoryImpl build() => MaktabaRepositoryImpl(
      catalogDataSource: catalog,
      remoteDataSource: remote,
      cacheDataSource: cache,
      downloadedDataSource: downloaded,
      settingsDataSource: settings,
      recentDataSource: recent,
      readingPositionDataSource: positions,
    );

    setUp(() {
      catalog = _FakeCatalog(<BookEntity>[
        _book(
          id: 'fiqh.one',
          title: 'كتاب الفقه',
          author: 'الفقيه',
          category: 'fiqh',
        ),
        _book(
          id: 'fiqh.shia',
          title: 'فقه شيعي',
          author: 'شيعي',
          category: 'fiqh',
          isShia: true,
        ),
        _book(
          id: 'turath.one',
          title: 'تراث',
          author: 'مؤلف',
          category: 'turath',
        ),
      ]);
      remote = _FakeRemote();
      cache = _FakeCache();
      settings = _FakeSettings();
      recent = _FakeRecent();
      downloaded = _FakeDownloaded();
      positions = _FakePositions();
    });

    test('serializes the hadith and tafsir source counts', () async {
      final result = await build().getCategories();

      final categories = (result as Success<List<MaktabaCategoryEntity>>).data;
      expect(categories, hasLength(11));
      expect(_count(categories, 'hadith'), 9);
      expect(_count(categories, 'tafsir'), 8);
      expect(_count(categories, 'fiqh'), 2);
      expect(_count(categories, 'turath'), 1);
      expect(_count(categories, 'history'), 0);
    });

    test('hides Shia-tagged books from the counts', () async {
      settings.value = const MaktabaSettingsEntity(hideShia: true);

      final result = await build().getCategories();

      final categories = (result as Success<List<MaktabaCategoryEntity>>).data;
      expect(_count(categories, 'fiqh'), 1);
    });

    test('lists the hadith sources before the indexed hadith books', () async {
      catalog.books.add(
        _book(
          id: 'hadith.one',
          title: 'كتاب حديث',
          author: 'مؤلف',
          category: 'hadith',
        ),
      );

      final result = await build().getBooks('hadith');

      final books = (result as Success<List<BookEntity>>).data;
      expect(books, hasLength(10));
      expect(books.first.kind, BookKind.hadith);
      expect(books[8].kind, BookKind.hadith);
      expect(books.last.kind, BookKind.openiti);
    });

    test('lists the tafsir sources before the indexed tafsir books', () async {
      catalog.books.add(
        _book(
          id: 'tafsir.one',
          title: 'تفسير',
          author: 'مؤلف',
          category: 'tafsir',
        ),
      );

      final result = await build().getBooks('tafsir');

      final books = (result as Success<List<BookEntity>>).data;
      expect(books, hasLength(9));
      expect(books.first.kind, BookKind.tafsir);
      expect(books.last.kind, BookKind.openiti);
    });

    test('filters a normal category and drops hidden Shia books', () async {
      settings.value = const MaktabaSettingsEntity(hideShia: true);

      final result = await build().getBooks('fiqh');

      final books = (result as Success<List<BookEntity>>).data;
      expect(books, hasLength(1));
      expect(books.single.id, 'fiqh.one');
    });

    test('searches by title and author tokens', () async {
      final result = await build().searchBooks('فقه الفقيه');

      final books = (result as Success<List<BookEntity>>).data;
      expect(books.single.id, 'fiqh.one');
    });

    test('returns no results for a blank query', () async {
      final result = await build().searchBooks('   ');

      expect((result as Success<List<BookEntity>>).data, isEmpty);
      expect(catalog.calls, 0);
    });

    test('caps the search results', () async {
      final many = <BookEntity>[
        for (var index = 0; index < 250; index++)
          _book(
            id: 'fiqh.$index',
            title: 'فقه',
            author: 'مؤلف',
            category: 'fiqh',
          ),
      ];
      catalog.books
        ..clear()
        ..addAll(many);

      final result = await build().searchBooks('فقه');

      expect(
        (result as Success<List<BookEntity>>).data,
        hasLength(MaktabaConstants.searchLimit),
      );
    });

    test('resolves a hadith editor, a tafsir slug and an open book', () async {
      final repository = build();

      final hadith = await repository.findBook('ara-bukhari');
      final tafsir = await repository.findBook('tafsir-ar-tafsir-muyassar');
      final open = await repository.findBook('fiqh.one');

      expect((hadith as Success<BookEntity>).data.kind, BookKind.hadith);
      expect((tafsir as Success<BookEntity>).data.kind, BookKind.tafsir);
      expect((open as Success<BookEntity>).data.id, 'fiqh.one');
    });

    test('fails for an unknown book id', () async {
      final result = await build().findBook('missing');

      expect(result, isA<FailureResult<BookEntity>>());
    });

    test('resolves a book synchronously once the index is loaded', () async {
      final repository = build();

      // Hadith and tafsir books come from static sources, no index needed.
      expect(repository.bookSnapshot('ara-bukhari')?.kind, BookKind.hadith);
      expect(repository.bookSnapshot('tafsir-ar-tafsir-muyassar'), isNotNull);
      // Indexed books wait for the bundled catalog.
      expect(repository.bookSnapshot('fiqh.one'), isNull);

      await repository.getCategories();

      expect(repository.bookSnapshot('fiqh.one')?.title, 'كتاب الفقه');
      expect(repository.bookSnapshot('missing'), isNull);
    });

    test('resolves recent books newest first and skips unknown ids', () async {
      recent.ids.addAll(<String>['turath.one', 'missing', 'fiqh.one']);

      final result = await build().getRecentBooks();

      final books = (result as Success<List<BookEntity>>).data;
      expect(
        books.map((book) => book.id),
        <String>['turath.one', 'fiqh.one'],
      );
    });

    test('hides Shia-tagged recent books when the setting is on', () async {
      settings.value = const MaktabaSettingsEntity(hideShia: true);
      recent.ids.add('fiqh.shia');

      final result = await build().getRecentBooks();

      expect((result as Success<List<BookEntity>>).data, isEmpty);
    });

    test('marks a book as opened at the front without duplicates', () async {
      final repository = build();
      await repository.markBookOpened('fiqh.one');
      await repository.markBookOpened('turath.one');
      await repository.markBookOpened('fiqh.one');

      expect(recent.ids, <String>['fiqh.one', 'turath.one']);
    });

    test('caps the stored recent ids', () async {
      final repository = build();
      for (var index = 0; index < 24; index++) {
        await repository.markBookOpened('fiqh.$index');
      }

      expect(recent.ids, hasLength(AppConstants.maktabaRecentBooksStoredLimit));
      expect(recent.ids.first, 'fiqh.23');
    });

    test(
      'lists downloaded books newest first and drops deleted ones',
      () async {
        final repository = build();
        final first = catalog.books.first;
        final second = catalog.books.last;
        remote.texts[MaktabaConstants.openitiUrl(first.reference)] =
            _openitiText;
        remote.texts[MaktabaConstants.openitiUrl(second.reference)] =
            _openitiText;

        await repository.downloadBook(first);
        await repository.downloadBook(second);

        final listed = await repository.getDownloadedBooks();
        expect(
          (listed as Success<List<BookEntity>>).data.map((book) => book.id),
          <String>[second.id, first.id],
        );

        await repository.deleteBookDownload(first);
        final afterDelete = await repository.getDownloadedBooks();
        expect(
          (afterDelete as Success<List<BookEntity>>).data.map(
            (book) => book.id,
          ),
          <String>[second.id],
        );

        await repository.clearCache();
        final afterClear = await repository.getDownloadedBooks();
        expect((afterClear as Success<List<BookEntity>>).data, isEmpty);
      },
    );

    test(
      'exposes the resolved downloaded list synchronously for an instant «كتبي»',
      () async {
        final repository = build();
        // Before the index loads there is nothing to resolve yet.
        expect(repository.downloadedBooksSnapshot(), isNull);

        await repository.getCategories();
        final first = catalog.books.first;
        downloaded.ids.add(first.id);
        expect(
          repository.downloadedBooksSnapshot()?.map((book) => book.id),
          <String>[first.id],
        );

        // A download and a delete both move the synchronous list.
        final second = catalog.books.last;
        remote.texts[MaktabaConstants.openitiUrl(second.reference)] =
            _openitiText;
        await repository.downloadBook(second);
        expect(
          repository.downloadedBooksSnapshot()?.map((book) => book.id),
          <String>[second.id, first.id],
        );

        await repository.deleteBookDownload(first);
        expect(
          repository.downloadedBooksSnapshot()?.map((book) => book.id),
          <String>[second.id],
        );

        await repository.clearCache();
        expect(repository.downloadedBooksSnapshot(), isEmpty);
      },
    );

    test(
      'reads an open book online without saving it, then serves it from memory',
      () async {
        final repository = build();
        final book = catalog.books.first;
        remote.texts[MaktabaConstants.openitiUrl(book.reference)] =
            _openitiText;

        final first = await repository.getBookContent(book);
        final second = await repository.getBookContent(book);

        expect((first as Success<ParsedBookEntity>).data.passages, isNotEmpty);
        expect((second as Success<ParsedBookEntity>).data.passages, isNotEmpty);
        expect(remote.requested, hasLength(1));
        // An online read is never stored: only an explicit download saves it.
        expect(cache.store, isEmpty);
      },
    );

    test('downloads and saves a book for offline reading', () async {
      final repository = build();
      final book = catalog.books.first;
      final url = MaktabaConstants.openitiUrl(book.reference);
      remote.texts[url] = _openitiText;

      final downloaded = await repository.downloadBook(book);
      final saved = await repository.isBookDownloaded(book);

      expect(downloaded, isA<Success<void>>());
      expect((saved as Success<bool>).data, isTrue);
      expect(cache.store.containsKey(url), isTrue);
      // A small book needs one range request, not several parts.
      expect(remote.requested, hasLength(1));
    });

    test('downloads a large book in parts instead of one request', () async {
      final repository = build();
      final book = _book(
        id: 'fiqh.large',
        title: 'كتاب كبير',
        author: 'مؤلف',
        category: 'fiqh',
        sizeKb: 2048,
      );
      catalog.books.add(book);
      final url = MaktabaConstants.openitiUrl(book.reference);
      final text = 'ا' * (MaktabaConstants.downloadChunkBytes + 10);
      remote.texts[url] = text;

      final result = await repository.downloadBook(book);

      expect(result, isA<Success<void>>());
      // The bytes are joined back in order, including characters that sit
      // across a chunk boundary.
      expect(cache.store[url], text);
      expect(remote.requested, hasLength(3));
      expect(remote.requested.first, contains('bytes 0-'));
      expect(remote.requested[1], contains('bytes 1048576-'));
      expect(remote.requested.last, contains('bytes 2097152-'));
    });

    test('deletes one saved book and keeps the rest of the cache', () async {
      final repository = build();
      final book = catalog.books.first;
      final other = catalog.books.last;
      remote.texts[MaktabaConstants.openitiUrl(book.reference)] = _openitiText;
      remote.texts[MaktabaConstants.openitiUrl(other.reference)] = _openitiText;
      await repository.downloadBook(book);
      await repository.downloadBook(other);

      final deleted = await repository.deleteBookDownload(book);
      final saved = await repository.isBookDownloaded(book);

      expect(deleted, isA<Success<void>>());
      expect((saved as Success<bool>).data, isFalse);
      expect(cache.store, hasLength(1));
    });

    test('downloads and deletes every section of a hadith book', () async {
      final repository = build();
      final book = await _hadithBook(repository, 'ara-nawawi');
      final url = MaktabaConstants.hadithSectionUrl(book.reference, 1);
      remote.texts[url] = jsonEncode(<String, dynamic>{
        'hadiths': <dynamic>[
          <String, dynamic>{'hadithnumber': 1, 'text': 'حديث'},
        ],
      });

      final downloaded = await repository.downloadBook(book);
      final saved = await repository.isBookDownloaded(book);

      expect(downloaded, isA<Success<void>>());
      expect((saved as Success<bool>).data, isTrue);
      expect(cache.store.containsKey(url), isTrue);

      final deleted = await repository.deleteBookDownload(book);
      final afterDelete = await repository.isBookDownloaded(book);

      expect(deleted, isA<Success<void>>());
      expect((afterDelete as Success<bool>).data, isFalse);
      expect(cache.store, isEmpty);
    });

    test('downloads and deletes a whole tafsir', () async {
      final repository = build();
      final book = await _tafsirBook(repository, 'ar-tafsir-muyassar');
      for (var surah = 1; surah <= maktabaSurahNames.length; surah++) {
        remote.texts[MaktabaConstants.tafsirUrl(
          book.reference,
          surah,
        )] = jsonEncode(<dynamic>[
          <String, dynamic>{'ayah': 1, 'text': 'تفسير'},
        ]);
      }
      _stubQuran(remote);

      final downloaded = await repository.downloadBook(book);
      final saved = await repository.isBookDownloaded(book);

      expect(downloaded, isA<Success<void>>());
      expect((saved as Success<bool>).data, isTrue);
      // Every surah plus the shared Quran text that the pages display.
      expect(cache.store, hasLength(maktabaSurahNames.length + 1));
      expect(cache.store.containsKey(MaktabaConstants.quranUrl), isTrue);

      final deleted = await repository.deleteBookDownload(book);
      final afterDelete = await repository.isBookDownloaded(book);

      expect(deleted, isA<Success<void>>());
      expect((afterDelete as Success<bool>).data, isFalse);
      expect(cache.store, isEmpty);
    });

    test('keeps the shared Quran text while another tafsir is saved', () async {
      final repository = build();
      final first = await _tafsirBook(repository, 'ar-tafsir-muyassar');
      final second = await _tafsirBook(repository, 'ar-tafsir-al-jalalayn');
      _stubQuran(remote);
      for (final book in <BookEntity>[first, second]) {
        for (var surah = 1; surah <= maktabaSurahNames.length; surah++) {
          remote.texts[MaktabaConstants.tafsirUrl(
            book.reference,
            surah,
          )] = jsonEncode(<dynamic>[
            <String, dynamic>{'ayah': 1, 'text': 'تفسير'},
          ]);
        }
        await repository.downloadBook(book);
      }

      await repository.deleteBookDownload(first);

      expect(cache.store.containsKey(MaktabaConstants.quranUrl), isTrue);
      final saved = await repository.isBookDownloaded(second);
      expect((saved as Success<bool>).data, isTrue);

      await repository.deleteBookDownload(second);
      expect(cache.store, isEmpty);
    });

    test('saves and reads back a reading position', () async {
      final repository = build();

      final missing = await repository.getReadingPosition('book.one');
      expect((missing as Success<MaktabaReadingPositionEntity?>).data, isNull);

      await repository.saveReadingPosition(
        'book.one',
        const MaktabaReadingPositionEntity(section: 'باب', offset: 120),
      );
      final found = await repository.getReadingPosition('book.one');

      final position = (found as Success<MaktabaReadingPositionEntity?>).data;
      expect(position?.section, 'باب');
      expect(position?.offset, 120);
    });

    test('reads the saved position synchronously', () async {
      final repository = build();
      expect(repository.readingPositionSnapshot('book.one'), isNull);

      await repository.saveReadingPosition(
        'book.one',
        const MaktabaReadingPositionEntity(section: 'باب', offset: 120),
      );

      expect(repository.readingPositionSnapshot('book.one')?.offset, 120);
    });

    test('reads the download state synchronously', () async {
      final repository = build();
      final book = catalog.books.first;
      remote.texts[MaktabaConstants.openitiUrl(book.reference)] = _openitiText;

      expect(repository.isBookDownloadedSnapshot(book), isFalse);

      await repository.downloadBook(book);
      expect(repository.isBookDownloadedSnapshot(book), isTrue);

      await repository.deleteBookDownload(book);
      expect(repository.isBookDownloadedSnapshot(book), isFalse);
    });

    test('reuses the disk cache across repository instances', () async {
      final book = catalog.books.first;
      final url = MaktabaConstants.openitiUrl(book.reference);
      cache.store[url] = _openitiText;

      await build().getBookContent(book);

      expect(remote.requested, isEmpty);
    });

    test('exposes parsed content synchronously after the first read', () async {
      final repository = build();
      final book = catalog.books.first;
      remote.texts[MaktabaConstants.openitiUrl(book.reference)] = _openitiText;

      expect(repository.bookContentSnapshot(book), isNull);

      await repository.getBookContent(book);

      expect(repository.bookContentSnapshot(book)?.passages, isNotEmpty);
    });

    test('shares one parse between a prefetch and the reader', () async {
      final repository = build();
      final book = catalog.books.first;
      remote.texts[MaktabaConstants.openitiUrl(book.reference)] = _openitiText;

      final first = repository.getBookContent(book);
      final second = repository.getBookContent(book);

      await Future.wait(<Future<Object>>[first, second]);

      expect(remote.requested, hasLength(1));
    });

    test('rejects non-openiti content requests', () async {
      final repository = build();

      final result = await repository.getBookContent(
        _book(
          id: 'ara-bukhari',
          title: 'صحيح البخاري',
          author: '',
          category: 'hadith',
          kind: BookKind.hadith,
          reference: 'ara-bukhari',
        ),
      );

      expect(result, isA<FailureResult<ParsedBookEntity>>());
    });

    test('maps download failures to a network failure', () async {
      final book = catalog.books.first;
      remote.error = const MaktabaDownloadException(500);

      final result = await build().getBookContent(book);

      final failure = (result as FailureResult<ParsedBookEntity>).failure;
      expect(failure, isA<NetworkFailure>());
      expect(failure.message, AppStrings.maktabaDownloadError);
    });

    test('lists the sections of a hadith collection', () async {
      final book = await _hadithBook(build(), 'ara-nawawi');

      final result = await build().getHadithSections(book);

      final sections = (result as Success<List<dynamic>>).data;
      expect(sections.single.number, 1);
      expect(sections.single.title, 'Forty Hadith of an-Nawawi');
    });

    test(
      'reads a hadith section online without saving it, then serves it from '
      'memory',
      () async {
        final repository = build();
        final book = await _hadithBook(repository, 'ara-nawawi');
        final url = MaktabaConstants.hadithSectionUrl('ara-nawawi', 1);
        remote.texts[url] = jsonEncode(<String, dynamic>{
          'hadiths': <dynamic>[
            <String, dynamic>{'hadithnumber': 1, 'text': 'حديث'},
          ],
        });

        final first = await repository.getHadithSection(book, 1);
        final second = await repository.getHadithSection(book, 1);

        expect(
          (first as Success<List<PassageEntity>>).data.single.reference,
          '1',
        );
        expect((second as Success<List<PassageEntity>>).data, hasLength(1));
        expect(remote.requested, hasLength(1));
        // An online read is never stored: only an explicit download saves it.
        expect(cache.store, isEmpty);
      },
    );

    test('exposes the hadith section list without reading the disk', () async {
      final repository = build();
      final book = await _hadithBook(repository, 'ara-nawawi');

      final sections = repository.hadithSectionsSnapshot(book);

      expect(sections?.single.number, 1);
      expect(sections?.single.title, 'Forty Hadith of an-Nawawi');
      expect(remote.requested, isEmpty);
    });

    test('exposes a parsed hadith section synchronously', () async {
      final repository = build();
      final book = await _hadithBook(repository, 'ara-nawawi');
      final url = MaktabaConstants.hadithSectionUrl('ara-nawawi', 1);
      remote.texts[url] = jsonEncode(<String, dynamic>{
        'hadiths': <dynamic>[
          <String, dynamic>{'hadithnumber': 1, 'text': 'حديث'},
        ],
      });

      expect(repository.hadithSectionSnapshot(book, 1), isNull);

      await repository.getHadithSection(book, 1);

      expect(repository.hadithSectionSnapshot(book, 1), isNotEmpty);
      // An uncached section stays null instead of guessing.
      expect(repository.hadithSectionSnapshot(book, 2), isNull);
    });

    test(
      'reads a tafsir surah online without saving it, then serves it from '
      'memory',
      () async {
        final repository = build();
        final url = MaktabaConstants.tafsirUrl('ar-tafsir-muyassar', 1);
        remote.texts[url] = jsonEncode(<dynamic>[
          <String, dynamic>{'ayah': 1, 'text': 'تفسير'},
        ]);

        final first = await repository.getTafsirSurah(
          'ar-tafsir-muyassar',
          1,
        );
        final second = await repository.getTafsirSurah(
          'ar-tafsir-muyassar',
          1,
        );

        expect((first as Success<Map<int, String>>).data, <int, String>{
          1: 'تفسير',
        });
        expect((second as Success<Map<int, String>>).data, isNotEmpty);
        expect(remote.requested, hasLength(1));
        // An online read is never stored: only an explicit download saves it.
        expect(cache.store, isEmpty);
      },
    );

    test('exposes a parsed tafsir surah synchronously', () async {
      final repository = build();
      final url = MaktabaConstants.tafsirUrl('ar-tafsir-muyassar', 1);
      remote.texts[url] = jsonEncode(<dynamic>[
        <String, dynamic>{'ayah': 1, 'text': 'تفسير'},
      ]);

      expect(repository.tafsirSurahSnapshot('ar-tafsir-muyassar', 1), isNull);

      await repository.getTafsirSurah('ar-tafsir-muyassar', 1);

      expect(repository.tafsirSurahSnapshot('ar-tafsir-muyassar', 1), {
        1: 'تفسير',
      });
      // A different surah is still uncached.
      expect(repository.tafsirSurahSnapshot('ar-tafsir-muyassar', 2), isNull);
    });

    test('exposes a parsed Quran surah synchronously', () async {
      final repository = build();
      remote.texts[MaktabaConstants.quranUrl] = jsonEncode(<String, dynamic>{
        'quran': <dynamic>[
          <String, dynamic>{'chapter': 1, 'verse': 1, 'text': 'بسم الله'},
          <String, dynamic>{'chapter': 2, 'verse': 1, 'text': 'الم'},
        ],
      });

      expect(repository.quranSurahSnapshot(1), isNull);

      await repository.getQuranSurah(1);

      expect(repository.quranSurahSnapshot(1)?.single.text, 'بسم الله');
      expect(repository.quranSurahSnapshot(2)?.single.text, 'الم');
      expect(repository.quranSurahSnapshot(115), isNull);
      // Supporting Quran text read online is not stored either.
      expect(cache.store, isEmpty);
    });

    test('loads the Quran once for every surah', () async {
      final repository = build();
      remote.texts[MaktabaConstants.quranUrl] = jsonEncode(<String, dynamic>{
        'quran': <dynamic>[
          <String, dynamic>{'chapter': 1, 'verse': 1, 'text': 'بسم الله'},
          <String, dynamic>{'chapter': 2, 'verse': 1, 'text': 'الم'},
        ],
      });

      final first = await repository.getQuranSurah(1);
      final second = await repository.getQuranSurah(2);

      expect(
        (first as Success<List<PassageEntity>>).data.single.text,
        'بسم الله',
      );
      expect((second as Success<List<PassageEntity>>).data.single.text, 'الم');
      expect(remote.requested, hasLength(1));
      expect(cache.store, isEmpty);
    });

    test('rejects an out-of-range Quran surah', () async {
      final repository = build();
      remote.texts[MaktabaConstants.quranUrl] = jsonEncode(<String, dynamic>{
        'quran': <dynamic>[],
      });

      final result = await repository.getQuranSurah(115);

      expect(result, isA<FailureResult<List<PassageEntity>>>());
    });

    test('reads and persists the settings', () async {
      final repository = build();

      final read = await repository.getSettings();
      expect(
        (read as Success<MaktabaSettingsEntity>).data.useJsDelivr,
        isFalse,
      );

      final write = await repository.updateSettings(
        const MaktabaSettingsEntity(useJsDelivr: true, hideShia: true),
      );

      expect(write, isA<Success<void>>());
      expect(settings.value.useJsDelivr, isTrue);
      expect(settings.value.hideShia, isTrue);
    });

    test('reports the cache size and clears it', () async {
      final repository = build();
      final book = catalog.books.first;
      remote.texts[MaktabaConstants.openitiUrl(book.reference)] = _openitiText;
      await repository.downloadBook(book);

      final size = await repository.getCacheSizeMegabytes();
      expect((size as Success<double>).data, greaterThan(0));

      final cleared = await repository.clearCache();
      expect(cleared, isA<Success<void>>());
      expect(cache.store, isEmpty);

      final sizeAfter = await repository.getCacheSizeMegabytes();
      expect((sizeAfter as Success<double>).data, 0);
    });
  });
}

Future<BookEntity> _hadithBook(
  MaktabaRepositoryImpl repository,
  String edition,
) async {
  final result = await repository.findBook(edition);
  return (result as Success<BookEntity>).data;
}

Future<BookEntity> _tafsirBook(
  MaktabaRepositoryImpl repository,
  String slug,
) async {
  final result = await repository.findBook('tafsir-$slug');
  return (result as Success<BookEntity>).data;
}

void _stubQuran(_FakeRemote remote) {
  remote.texts[MaktabaConstants.quranUrl] = jsonEncode(<String, dynamic>{
    'quran': <dynamic>[
      <String, dynamic>{'chapter': 1, 'verse': 1, 'text': 'بسم الله'},
    ],
  });
}

int _count(List<MaktabaCategoryEntity> categories, String key) =>
    categories.firstWhere((category) => category.category == key).count;

BookEntity _book({
  required String id,
  required String title,
  required String author,
  required String category,
  BookKind kind = BookKind.openiti,
  bool isShia = false,
  int sizeKb = 100,
  int deathYear = 0,
  String? reference,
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

const _openitiText = '''
#META#Header#End#
### | 1. باب
نص الكتاب.
PageV01P002
نص آخر.
''';

class _FakeCatalog implements MaktabaCatalogDataSource {
  _FakeCatalog(this.books);

  final List<BookEntity> books;
  int calls = 0;

  @override
  Future<List<BookEntity>> loadCatalog() async {
    calls++;
    return books;
  }
}

class _FakeRemote implements MaktabaRemoteDataSource {
  final Map<String, String> texts = {};
  final List<String> requested = [];
  Object? error;

  @override
  Future<String> fetchText(String url, {required bool useJsDelivr}) async {
    requested.add(url);
    if (error != null) throw error!;
    final text = texts[url];
    if (text == null) throw const MaktabaDownloadException(404);
    return text;
  }

  @override
  Future<MaktabaTextChunk> fetchChunk(
    String url, {
    required int start,
    required int end,
    required bool useJsDelivr,
  }) async {
    requested.add('$url bytes $start-$end');
    if (error != null) throw error!;
    final text = texts[url];
    if (text == null) throw const MaktabaDownloadException(404);
    final bytes = utf8.encode(text);
    if (start >= bytes.length) {
      return const MaktabaTextChunk(
        bytes: <int>[],
        totalBytes: 0,
        partial: true,
      );
    }
    final stop = end + 1 < bytes.length ? end + 1 : bytes.length;
    return MaktabaTextChunk(
      bytes: bytes.sublist(start, stop),
      totalBytes: bytes.length,
      partial: true,
    );
  }
}

class _FakeCache implements MaktabaCacheDataSource {
  final Map<String, String> store = {};

  @override
  Future<String?> readText(String url) async => store[url];

  @override
  Future<void> writeText(String url, String text) async {
    store[url] = text;
  }

  @override
  Future<bool> hasText(String url) async => store.containsKey(url);

  @override
  Future<void> deleteText(String url) async {
    store.remove(url);
  }

  @override
  Future<double> sizeMegabytes() async {
    var total = 0;
    for (final text in store.values) {
      total += text.length;
    }
    return total / (1024 * 1024);
  }

  @override
  Future<void> clear() async {
    store.clear();
  }
}

class _FakePositions implements MaktabaReadingPositionDataSource {
  final Map<String, MaktabaReadingPositionEntity> store = {};

  @override
  MaktabaReadingPositionEntity? read(String key) => store[key];

  @override
  Future<void> write(String key, MaktabaReadingPositionEntity position) async {
    store[key] = position;
  }
}

class _FakeSettings implements MaktabaSettingsDataSource {
  MaktabaSettingsEntity value = const MaktabaSettingsEntity();

  @override
  MaktabaSettingsEntity read() => value;

  @override
  Future<void> write(MaktabaSettingsEntity settings) async {
    value = settings;
  }
}

class _FakeDownloaded implements MaktabaDownloadedDataSource {
  final List<String> ids = <String>[];

  @override
  List<String> readIds() => List<String>.of(ids);

  @override
  Future<void> writeIds(List<String> ids) async {
    this.ids
      ..clear()
      ..addAll(ids);
  }
}

class _FakeRecent implements MaktabaRecentDataSource {
  final List<String> ids = <String>[];

  @override
  List<String> readIds() => List<String>.of(ids);

  @override
  Future<void> writeIds(List<String> ids) async {
    this.ids
      ..clear()
      ..addAll(ids);
  }
}
