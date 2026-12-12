import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';

import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaReaderCubit', () {
    late FakeMaktabaRepository repository;
    late MaktabaReaderCubit cubit;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
      final sl = GetIt.instance;
      cubit = MaktabaReaderCubit(
        sl<FindMaktabaBookUseCase>(),
        sl<GetMaktabaBookContentUseCase>(),
        sl<GetMaktabaHadithSectionsUseCase>(),
        sl<GetMaktabaHadithSectionUseCase>(),
        sl<GetMaktabaReadingPositionUseCase>(),
        sl<SaveMaktabaReadingPositionUseCase>(),
        sl<GetMaktabaSettingsUseCase>(),
        sl<UpdateMaktabaSettingsUseCase>(),
        sl<GetMaktabaBookmarksUseCase>(),
        sl<SaveMaktabaBookmarkUseCase>(),
        sl<RemoveMaktabaBookmarkUseCase>(),
      );
    });

    tearDown(() async {
      await cubit.close();
      GetIt.instance.reset();
    });

    test('opens a hadith collection at its first section', () async {
      await cubit.load('ara-bukhari');

      final state = cubit.state as MaktabaReaderLoaded;
      expect(state.book.id, 'ara-bukhari');
      expect(state.activeChapter?.number, 1);
      expect(state.passages.single.text, 'حديث رقم 1');
      expect(state.chapters, hasLength(2));
    });

    test('resumes the saved section and offset', () async {
      repository.positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
        sectionNumber: 2,
        offset: 30,
        progress: 0.6,
      );

      await cubit.load('ara-bukhari');

      final state = cubit.state as MaktabaReaderLoaded;
      expect(state.activeChapter?.number, 2);
      expect(state.restoreOffset, 30);
    });

    test('an explicit chapter wins over the saved position', () async {
      repository.positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
        sectionNumber: 2,
      );

      await cubit.load('ara-bukhari', sectionNumber: 1);

      expect((cubit.state as MaktabaReaderLoaded).activeChapter?.number, 1);
    });

    test('opens an OpenITI book with its chapter list', () async {
      await cubit.load('book-1');

      final state = cubit.state as MaktabaReaderLoaded;
      expect(state.chapters.map((chapter) => chapter.name), [
        'كتاب التوحيد',
        'باب فضل التوحيد',
      ]);
      expect(state.passages, hasLength(3));
    });

    test('selecting a chapter narrows the passages', () async {
      await cubit.load('book-1');

      await cubit.selectChapter(
        const MaktabaReaderChapter(
          title: 'باب فضل التوحيد',
          name: 'باب فضل التوحيد',
          count: 1,
        ),
      );

      final state = cubit.state as MaktabaReaderLoaded;
      expect(state.passages.single.text, 'نص.');
      expect(repository.positions['book-1']?.section, 'باب فضل التوحيد');
    });

    test('saves the reading position as a descriptor', () async {
      await cubit.load('ara-bukhari');

      await cubit.savePosition(21, progress: 0.25);

      final saved = repository.positions['ara-bukhari']!;
      expect(saved.sectionNumber, 1);
      expect(saved.offset, 21);
      expect(saved.progress, 0.25);
    });

    test('marks a page, unmarks it and marks it again', () async {
      await cubit.load('ara-bukhari');

      expect(cubit.isBookmarked(5), isFalse);
      expect(
        await cubit.toggleBookmark(pageNumber: 1, offset: 5),
        isTrue,
      );
      expect(cubit.isBookmarked(5), isTrue);
      expect((cubit.state as MaktabaReaderLoaded).bookmarks, hasLength(1));

      expect(
        await cubit.toggleBookmark(pageNumber: 1, offset: 5),
        isTrue,
      );
      expect(cubit.isBookmarked(5), isFalse);

      expect(
        await cubit.toggleBookmark(pageNumber: 1, offset: 5),
        isTrue,
      );
      expect(cubit.isBookmarked(5), isTrue);
      expect(repository.bookmarkSaveCalls, 2);
      expect(repository.bookmarkRemoveCalls, 1);
    });

    test('keeps the chosen font size and persists it', () async {
      await cubit.load('ara-bukhari');

      cubit.previewFontSize(22);
      expect((cubit.state as MaktabaReaderLoaded).fontSize, 22);
      expect(repository.settings.readerFontSize, isNot(22));

      await cubit.persistFontSize();

      expect(repository.settings.readerFontSize, 22);
    });

    test('a failed fetch shows the offline message and retries', () async {
      repository.failSection = true;

      await cubit.load('ara-bukhari');

      final failed = cubit.state as MaktabaReaderError;
      expect(failed.message, isNotEmpty);

      repository.failSection = false;
      await cubit.retry();

      expect(cubit.state, isA<MaktabaReaderLoaded>());
    });

    test('closing the reader cancels the request it started', () async {
      await cubit.load('ara-bukhari');
      final token = repository.lastCancelToken;
      expect(token, isNotNull);

      await cubit.close();

      expect(token!.isCancelled, isTrue);
    });
  });
}
