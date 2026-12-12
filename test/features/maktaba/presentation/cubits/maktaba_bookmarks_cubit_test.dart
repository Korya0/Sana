import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_bookmarks_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/remove_maktaba_bookmark_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_bookmarks/maktaba_bookmarks_state.dart';

import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBookmarksCubit', () {
    late FakeMaktabaRepository repository;
    late MaktabaBookmarksCubit cubit;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
      final sl = GetIt.instance;
      cubit = MaktabaBookmarksCubit(
        sl<GetMaktabaBookmarksUseCase>(),
        sl<RemoveMaktabaBookmarkUseCase>(),
        sl<GetMaktabaRecentBooksUseCase>(),
        sl<GetMaktabaReadingPositionUseCase>(),
      );
    });

    tearDown(() async {
      await cubit.close();
      GetIt.instance.reset();
    });

    test('groups the bookmarks by book in started order', () async {
      repository
        ..recent = <BookEntity>[hadithBook(), openitiBook()]
        ..bookmarks = <MaktabaBookmarkEntity>[
          const MaktabaBookmarkEntity(
            bookId: 'book-1',
            bookTitle: 'كتاب التوحيد',
            pageNumber: 4,
            offset: 90,
          ),
          const MaktabaBookmarkEntity(
            bookId: 'ara-bukhari',
            bookTitle: 'صحيح البخاري',
            pageNumber: 2,
            offset: 30,
          ),
        ];

      await cubit.load();

      final state = cubit.state as MaktabaBookmarksLoaded;
      expect(state.groups.map((group) => group.bookId), [
        'ara-bukhari',
        'book-1',
      ]);
      expect(state.groups.first.bookmarks.single.pageNumber, 2);
    });

    test(
      'offers «أكمل قراءة» from the newest started book with a position',
      () async {
        repository
          ..recent = <BookEntity>[openitiBook(), hadithBook()]
          ..positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
            sectionNumber: 2,
            offset: 40,
            progress: 0.5,
          )
          ..positions['book-1'] = const MaktabaReadingPositionEntity(offset: 9);

        await cubit.load();

        final state = cubit.state as MaktabaBookmarksLoaded;
        expect(state.resume?.book.id, 'book-1');

        repository.positions.remove('book-1');
        await cubit.load();
        expect(
          (cubit.state as MaktabaBookmarksLoaded).resume?.book.id,
          'ara-bukhari',
        );
      },
    );

    test('removing a bookmark reloads the sheet', () async {
      const bookmark = MaktabaBookmarkEntity(
        bookId: 'ara-bukhari',
        bookTitle: 'صحيح البخاري',
        pageNumber: 1,
        offset: 0,
      );
      repository.bookmarks = <MaktabaBookmarkEntity>[bookmark];
      await cubit.load();

      final removed = await cubit.remove(bookmark);

      expect(removed, isTrue);
      expect(repository.bookmarkRemoveCalls, 1);
      expect((cubit.state as MaktabaBookmarksLoaded).groups, isEmpty);
    });

    test('a storage failure shows the error', () async {
      repository.failBookmarks = true;

      await cubit.load();

      expect(cubit.state, isA<MaktabaBookmarksError>());
    });
  });
}
