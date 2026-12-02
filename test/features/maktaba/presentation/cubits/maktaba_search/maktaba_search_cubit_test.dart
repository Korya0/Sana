import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/search_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_state.dart';

import '../../../helpers/fake_maktaba_repository.dart';

void main() {
  late FakeMaktabaRepository repository;
  late MaktabaSearchCubit cubit;

  setUp(() {
    repository = FakeMaktabaRepository();
    cubit = MaktabaSearchCubit(SearchMaktabaBooksUseCase(repository));
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('starts in the initial state', () {
    expect(cubit.state, isA<MaktabaSearchInitial>());
  });

  test('a blank query returns to the initial state', () async {
    await cubit.search('   ');
    expect(cubit.state, isA<MaktabaSearchInitial>());
  });

  test('search emits loading then the results', () async {
    repository.searchResults = <BookEntity>[
      testMaktabaBook(id: 'a', title: 'كتاب'),
    ];

    final states = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        isA<MaktabaSearchLoading>(),
        isA<MaktabaSearchLoaded>(),
      ]),
    );

    await cubit.search('كتاب');
    await states;

    final loaded = cubit.state as MaktabaSearchLoaded;
    expect(loaded.results, hasLength(1));
    expect(loaded.query, 'كتاب');
  });

  test('search emits empty when nothing matches', () async {
    repository.searchResults = <BookEntity>[];

    await cubit.search('xyz');

    expect(cubit.state, isA<MaktabaSearchEmpty>());
    expect((cubit.state as MaktabaSearchEmpty).query, 'xyz');
  });

  test('search emits the error message on failure', () async {
    repository.failure = const CacheFailure(message: 'broken');

    await cubit.search('x');

    expect(cubit.state, isA<MaktabaSearchError>());
    expect((cubit.state as MaktabaSearchError).message, 'broken');
  });

  test('clear resets the state', () async {
    repository.searchResults = <BookEntity>[
      testMaktabaBook(id: 'a', title: 'كتاب'),
    ];
    await cubit.search('كتاب');

    cubit.clear();

    expect(cubit.state, isA<MaktabaSearchInitial>());
  });

  test('stale responses are ignored', () async {
    final completers = <String, Completer<Result<List<BookEntity>>>>{};
    repository.onSearch = (query) => completers
        .putIfAbsent(query, Completer<Result<List<BookEntity>>>.new)
        .future;

    final first = cubit.search('قديم');
    final second = cubit.search('جديد');

    completers['جديد']!.complete(
      Success(<BookEntity>[testMaktabaBook(id: 'new', title: 'جديد')]),
    );
    await second;
    expect((cubit.state as MaktabaSearchLoaded).query, 'جديد');

    completers['قديم']!.complete(
      Success(<BookEntity>[testMaktabaBook(id: 'old', title: 'قديم')]),
    );
    await first;

    expect((cubit.state as MaktabaSearchLoaded).query, 'جديد');
    expect((cubit.state as MaktabaSearchLoaded).results.single.id, 'new');
  });

  test('retry repeats the last query', () async {
    var calls = 0;
    repository.onSearch = (query) async {
      calls++;
      return Success(<BookEntity>[testMaktabaBook(id: query, title: query)]);
    };

    await cubit.search('كتاب');
    await cubit.retry();

    expect(calls, 2);
    expect((cubit.state as MaktabaSearchLoaded).query, 'كتاب');
  });
}
