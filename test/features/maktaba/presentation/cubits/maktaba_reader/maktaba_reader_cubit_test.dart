import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/domain/entities/book_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/hadith_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaReaderCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaReaderCubit(
      FindMaktabaBookUseCase(repository),
      GetMaktabaBookContentUseCase(repository),
      GetMaktabaHadithSectionsUseCase(repository),
      GetMaktabaHadithSectionUseCase(repository),
      GetMaktabaReadingPositionUseCase(repository),
      SaveMaktabaReadingPositionUseCase(repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts in the initial state', () {
    expect(cubit.state, isA<MaktabaReaderInitial>());
  });

  group('OpenITI book', () {
    setUp(() {
      repository.book = testMaktabaBook(
        id: 'fiqh.one',
        title: 'كتاب الفقه',
        author: 'الفقيه',
      );
      repository.content = ParsedBookEntity(
        passages: <PassageEntity>[
          testMaktabaPassage(
            section: 'باب الطهارة',
            reference: '1:1',
            text: 'الطهارة واجبة',
          ),
          testMaktabaPassage(
            section: 'باب الطهارة',
            reference: '1:2',
            text: 'الماء طهور',
          ),
          testMaktabaPassage(
            section: 'باب الصلاة',
            reference: '2:1',
            text: 'الصلاة عماد الدين',
          ),
        ],
        sections: const <BookSectionEntity>[
          BookSectionEntity(name: 'باب الطهارة', count: 2),
          BookSectionEntity(name: 'باب الصلاة', count: 1),
        ],
      );
    });

    test('load emits the whole book', () async {
      // A fast, device-local read goes straight to the content.
      final states = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<MaktabaReaderOpenitiLoaded>()]),
      );

      await cubit.load('fiqh.one');
      await states;

      final loaded = cubit.state as MaktabaReaderOpenitiLoaded;
      expect(loaded.book.id, 'fiqh.one');
      expect(loaded.passages, hasLength(3));
      expect(loaded.section, isNull);
      expect(loaded.query, '');
      expect(repository.loadContentCalls, 1);
    });

    test('restores cached content synchronously with its position', () {
      repository
        ..snapshotBook = repository.book
        ..snapshotContent = repository.content
        ..positions['fiqh.one'] = const MaktabaReadingPositionEntity(
          section: 'باب الصلاة',
          offset: 240,
        );

      // No await: the reader must be complete for its very first frame.
      final loading = cubit.load('fiqh.one');

      final state = cubit.state;
      expect(state, isA<MaktabaReaderOpenitiLoaded>());
      final loaded = state as MaktabaReaderOpenitiLoaded;
      expect(loaded.book.id, 'fiqh.one');
      expect(loaded.passages.single.reference, '2:1');
      expect(loaded.restoreOffset, 240);
      expect(repository.loadContentCalls, 0);

      return loading;
    });

    test('load resumes the saved section and offset', () async {
      repository.positions['fiqh.one'] = const MaktabaReadingPositionEntity(
        section: 'باب الصلاة',
        offset: 240,
      );

      await cubit.load('fiqh.one');

      final loaded = cubit.state as MaktabaReaderOpenitiLoaded;
      expect(loaded.section, 'باب الصلاة');
      expect(loaded.passages.single.reference, '2:1');
      expect(loaded.restoreOffset, 240);
    });

    test('selectSection filters the passages and null restores them', () async {
      await cubit.load('fiqh.one');

      cubit.selectSection('باب الصلاة');
      var loaded = cubit.state as MaktabaReaderOpenitiLoaded;
      expect(loaded.section, 'باب الصلاة');
      expect(loaded.passages.single.reference, '2:1');

      cubit.selectSection(null);
      loaded = cubit.state as MaktabaReaderOpenitiLoaded;
      expect(loaded.passages, hasLength(3));
    });

    test(
      'search filters by normalized text and clearSearch restores',
      () async {
        await cubit.load('fiqh.one');

        cubit.search('الماء');
        var loaded = cubit.state as MaktabaReaderOpenitiLoaded;
        expect(loaded.query, 'الماء');
        expect(loaded.passages.single.reference, '1:2');

        cubit.clearSearch();
        loaded = cubit.state as MaktabaReaderOpenitiLoaded;
        expect(loaded.passages, hasLength(3));
      },
    );

    test('search combines with the selected section', () async {
      await cubit.load('fiqh.one');
      cubit.selectSection('باب الطهارة');

      cubit.search('واجبة');

      final loaded = cubit.state as MaktabaReaderOpenitiLoaded;
      expect(loaded.passages.single.reference, '1:1');
    });

    test('selectSection and search are ignored before a load', () {
      cubit.selectSection('x');
      cubit.search('y');
      cubit.clearSearch();
      expect(cubit.state, isA<MaktabaReaderInitial>());
    });

    test('a content failure emits the error message', () async {
      repository.failure = const NetworkFailure(message: 'download failed');

      await cubit.load('fiqh.one');

      expect(cubit.state, isA<MaktabaReaderError>());
      expect((cubit.state as MaktabaReaderError).message, 'download failed');
    });

    test('retry reloads the content', () async {
      await cubit.load('fiqh.one');
      repository.loadContentCalls = 0;

      await cubit.retry();

      expect(repository.loadContentCalls, 1);
      expect(cubit.state, isA<MaktabaReaderOpenitiLoaded>());
    });
  });

  group('hadith book', () {
    setUp(() {
      repository.book = testMaktabaBook(
        id: 'ara-nawawi',
        title: 'الأربعون النووية',
        kind: BookKind.hadith,
        reference: 'ara-nawawi',
      );
      repository.hadithSections = const <HadithSectionEntity>[
        HadithSectionEntity(number: 1, title: 'Revelation'),
        HadithSectionEntity(number: 2, title: 'Belief'),
      ];
      repository.sectionPassages = <PassageEntity>[
        testMaktabaPassage(
          section: 'Revelation',
          reference: '1',
          text: 'حديث أول',
        ),
      ];
    });

    test('load downloads the first section', () async {
      // A fast, device-local read goes straight to the content.
      final states = expectLater(
        cubit.stream,
        emitsInOrder(<Matcher>[isA<MaktabaReaderHadithLoaded>()]),
      );

      await cubit.load('ara-nawawi');
      await states;

      final loaded = cubit.state as MaktabaReaderHadithLoaded;
      expect(loaded.book.id, 'ara-nawawi');
      expect(loaded.sectionNumber, 1);
      expect(loaded.sections, hasLength(2));
      expect(loaded.passages.single.text, 'حديث أول');
      expect(repository.hadithSectionCalls, 1);
    });

    test('load resumes the saved section and offset', () async {
      repository.positions['ara-nawawi'] = const MaktabaReadingPositionEntity(
        sectionNumber: 2,
        offset: 90,
      );

      await cubit.load('ara-nawawi');

      final loaded = cubit.state as MaktabaReaderHadithLoaded;
      expect(loaded.sectionNumber, 2);
      expect(loaded.restoreOffset, 90);
    });

    test('restores a cached section synchronously', () {
      repository
        ..snapshotBook = repository.book
        ..snapshotHadithSections = repository.hadithSections
        ..snapshotHadithPassages = <int, List<PassageEntity>>{
          1: repository.sectionPassages,
        }
        ..positions['ara-nawawi'] = const MaktabaReadingPositionEntity(
          sectionNumber: 1,
          offset: 90,
        );

      // No await: the cached section must be ready for the first frame.
      final loading = cubit.load('ara-nawawi');

      final state = cubit.state;
      expect(state, isA<MaktabaReaderHadithLoaded>());
      final loaded = state as MaktabaReaderHadithLoaded;
      expect(loaded.sectionNumber, 1);
      expect(loaded.passages.single.text, 'حديث أول');
      expect(loaded.restoreOffset, 90);
      expect(repository.hadithSectionCalls, 0);

      return loading;
    });

    test('selectHadithSection loads another section', () async {
      await cubit.load('ara-nawawi');

      await cubit.selectHadithSection(2);

      expect((cubit.state as MaktabaReaderHadithLoaded).sectionNumber, 2);
      expect(repository.hadithSectionCalls, 2);
    });

    test('switching sections never shows the loading state', () async {
      await cubit.load('ara-nawawi');

      final states = <MaktabaReaderState>[];
      final subscription = cubit.stream.listen(states.add);
      addTearDown(subscription.cancel);

      await cubit.selectHadithSection(2);

      expect(states.whereType<MaktabaReaderLoading>(), isEmpty);
      expect(states.whereType<MaktabaReaderHadithLoaded>(), isNotEmpty);
    });

    test('selectHadithSection is ignored before a load', () async {
      await cubit.selectHadithSection(2);
      expect(cubit.state, isA<MaktabaReaderInitial>());
      expect(repository.hadithSectionCalls, 0);
    });

    test('an empty section list emits the no-content error', () async {
      repository.hadithSections = const <HadithSectionEntity>[];

      await cubit.load('ara-nawawi');

      expect(cubit.state, isA<MaktabaReaderError>());
      expect(
        (cubit.state as MaktabaReaderError).message,
        AppStrings.maktabaNoContent,
      );
    });

    test('retry reloads the section list when it is empty', () async {
      repository.hadithSections = const <HadithSectionEntity>[];
      await cubit.load('ara-nawawi');

      repository.hadithSections = const <HadithSectionEntity>[
        HadithSectionEntity(number: 1, title: 'Revelation'),
      ];
      await cubit.retry();

      expect(cubit.state, isA<MaktabaReaderHadithLoaded>());
    });

    test('retry reloads the current section', () async {
      await cubit.load('ara-nawawi');
      await cubit.selectHadithSection(2);
      repository.hadithSectionCalls = 0;

      await cubit.retry();

      expect((cubit.state as MaktabaReaderHadithLoaded).sectionNumber, 2);
      expect(repository.hadithSectionCalls, 1);
    });
  });

  test('a tafsir book asks for its surah list', () async {
    repository.book = testMaktabaBook(
      id: 'tafsir-ar-tafsir-muyassar',
      title: 'التفسير الميسر',
      category: 'tafsir',
      kind: BookKind.tafsir,
      reference: 'ar-tafsir-muyassar',
    );

    await cubit.load('tafsir-ar-tafsir-muyassar');

    expect(cubit.state, isA<MaktabaReaderError>());
    expect(
      (cubit.state as MaktabaReaderError).message,
      AppStrings.maktabaTafsirBooks,
    );
  });

  test('a missing book emits the failure message', () async {
    repository.failure = const GeneralFailure(message: 'not found');

    await cubit.load('missing');

    expect(cubit.state, isA<MaktabaReaderError>());
    expect((cubit.state as MaktabaReaderError).message, 'not found');
  });

  test('retry after a missing book reloads by id', () async {
    repository.failure = const GeneralFailure(message: 'not found');
    await cubit.load('missing');

    repository
      ..failure = null
      ..book = testMaktabaBook(
        id: 'missing',
        title: 'كتاب',
        kind: BookKind.hadith,
      )
      ..hadithSections = const <HadithSectionEntity>[
        HadithSectionEntity(number: 1, title: 'Section'),
      ];

    await cubit.retry();

    expect(cubit.state, isA<MaktabaReaderHadithLoaded>());
  });
}
