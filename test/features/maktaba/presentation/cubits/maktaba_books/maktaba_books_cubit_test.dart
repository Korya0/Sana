import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_book_sort.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaBooksCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..books = <BookEntity>[
        testMaktabaBook(
          id: 'b',
          title: 'باب',
          author: 'زايد',
          deathYear: 300,
        ),
        testMaktabaBook(id: 'a', title: 'ألف', author: 'بكر', deathYear: 0),
        testMaktabaBook(id: 'c', title: 'جيم', author: 'حامد', deathYear: 200),
      ];
    cubit = MaktabaBooksCubit(GetMaktabaBooksUseCase(repository));
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('load emits loading then the original order', () async {
    final states = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        isA<MaktabaBooksLoading>(),
        isA<MaktabaBooksLoaded>(),
      ]),
    );

    await cubit.load('fiqh');
    await states;

    final loaded = cubit.state as MaktabaBooksLoaded;
    expect(loaded.sort, MaktabaBookSort.original);
    expect(loaded.books.map((book) => book.id), <String>['b', 'a', 'c']);
    expect(loaded.totalBooks, 3);
  });

  test('setQuery filters by title and author', () async {
    await cubit.load('fiqh');

    cubit.setQuery('ألف');
    expect((cubit.state as MaktabaBooksLoaded).books.single.id, 'a');

    cubit.setQuery('حامد');
    expect((cubit.state as MaktabaBooksLoaded).books.single.id, 'c');

    cubit.setQuery('');
    expect((cubit.state as MaktabaBooksLoaded).books, hasLength(3));
  });

  test('setSort sorts by title', () async {
    await cubit.load('fiqh');

    cubit.setSort(MaktabaBookSort.title);

    final loaded = cubit.state as MaktabaBooksLoaded;
    expect(loaded.sort, MaktabaBookSort.title);
    expect(loaded.books.map((book) => book.title), <String>[
      'ألف',
      'باب',
      'جيم',
    ]);
  });

  test('setSort sorts by death year and pushes unknown to the end', () async {
    await cubit.load('fiqh');

    cubit.setSort(MaktabaBookSort.authorDeath);

    final loaded = cubit.state as MaktabaBooksLoaded;
    expect(loaded.books.map((book) => book.id), <String>['c', 'b', 'a']);
  });

  test('setQuery and setSort are ignored before a load', () {
    cubit.setQuery('x');
    cubit.setSort(MaktabaBookSort.title);
    expect(cubit.state, isA<MaktabaBooksInitial>());
  });

  test('load emits the error message on failure', () async {
    repository.failure = const CacheFailure(message: 'nope');

    await cubit.load('fiqh');

    expect(cubit.state, isA<MaktabaBooksError>());
    expect((cubit.state as MaktabaBooksError).message, 'nope');
  });
}
