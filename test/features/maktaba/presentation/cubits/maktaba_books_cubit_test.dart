import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_filter.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';

import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBooksCubit', () {
    late FakeMaktabaRepository repository;
    late MaktabaBooksCubit cubit;

    setUp(() {
      repository = FakeMaktabaRepository(recent: <BookEntity>[hadithBook()]);
      registerMaktabaTestDependencies(repository);
      final sl = GetIt.instance;
      cubit = MaktabaBooksCubit(
        sl<GetMaktabaCategoriesUseCase>(),
        sl<GetMaktabaBooksUseCase>(),
        sl<GetMaktabaRecentBooksUseCase>(),
        sl<GetMaktabaReadingPositionUseCase>(),
      );
    });

    tearDown(() async {
      await cubit.close();
      GetIt.instance.reset();
    });

    test('starts on the started books and fills in after loading', () async {
      expect(cubit.state, isA<MaktabaBooksLoading>());

      await cubit.load();

      final state = cubit.state;
      expect(state, isA<MaktabaBooksLoaded>());
      final loaded = state as MaktabaBooksLoaded;
      expect(loaded.filter, const MaktabaBooksFilter.started());
      expect(loaded.entries.single.book.id, 'ara-bukhari');
      expect(loaded.categories, isNotEmpty);
    });

    test(
      'switching a category loads it and drops the previous selection',
      () async {
        await cubit.load();

        await cubit.select(const MaktabaBooksFilter.category('aqeedah'));

        final loaded = cubit.state as MaktabaBooksLoaded;
        expect(loaded.filter.categoryKey, 'aqeedah');
        expect(loaded.entries.single.book.id, 'book-1');
        expect(repository.lastCategoryKey, 'aqeedah');
        expect(
          loaded.query,
          isEmpty,
          reason: 'a new selection clears the search',
        );
      },
    );

    test('«الكل» asks for the whole catalog once', () async {
      await cubit.load();
      final callsBefore = repository.booksCalls;

      await cubit.select(const MaktabaBooksFilter.all());

      final loaded = cubit.state as MaktabaBooksLoaded;
      expect(loaded.entries, hasLength(2));
      expect(repository.booksCalls, callsBefore + 1);
      expect(repository.lastCategoryKey, isNull);
    });

    test('search only filters the selected category', () async {
      await cubit.load();
      await cubit.select(const MaktabaBooksFilter.category('aqeedah'));

      cubit.search('التوحيد');
      final matched = cubit.state as MaktabaBooksLoaded;
      expect(matched.entries.single.book.id, 'book-1');
      expect(matched.isSearching, isTrue);

      // A title from another category never shows up inside this one.
      cubit.search('البخاري');
      final empty = cubit.state as MaktabaBooksLoaded;
      expect(empty.entries, isEmpty);
    });

    test('a failing catalog surfaces the error and retries', () async {
      repository.failCatalog = true;

      await cubit.load();

      expect(cubit.state, isA<MaktabaBooksError>());

      repository.failCatalog = false;
      await cubit.retry();

      expect(cubit.state, isA<MaktabaBooksLoaded>());
    });

    test('a failing selection keeps the error state', () async {
      await cubit.load();
      repository.failCatalog = true;

      await cubit.select(const MaktabaBooksFilter.all());

      expect(cubit.state, isA<MaktabaBooksError>());
    });
  });
}
