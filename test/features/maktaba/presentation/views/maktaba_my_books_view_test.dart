import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_downloaded_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_my_books/maktaba_my_books_state.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_my_books_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import 'maktaba_view_harness.dart';

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository();
    sl.registerFactory<MaktabaMyBooksCubit>(
      () => MaktabaMyBooksCubit(GetMaktabaDownloadedBooksUseCase(repository)),
    );
  });

  tearDown(() async => sl.reset());

  test('starts loaded when the books were already resolved', () {
    repository.downloadedSnapshot = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق'),
    ];

    final cubit = sl<MaktabaMyBooksCubit>();
    addTearDown(cubit.close);

    expect(
      (cubit.state as MaktabaMyBooksLoaded).books.single.id,
      'b1',
    );
  });

  test('load emits the downloaded books', () async {
    repository.downloadedBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق'),
    ];

    final cubit = sl<MaktabaMyBooksCubit>();
    addTearDown(cubit.close);

    await cubit.load();

    final loaded = cubit.state as MaktabaMyBooksLoaded;
    expect(loaded.books.single.id, 'b1');
  });

  test('load emits the error message on failure', () async {
    repository.failure = const CacheFailure(message: 'offline');

    final cubit = sl<MaktabaMyBooksCubit>();
    addTearDown(cubit.close);

    await cubit.load();

    expect(cubit.state, isA<MaktabaMyBooksError>());
    expect((cubit.state as MaktabaMyBooksError).message, 'offline');
  });

  testWidgets('lists the downloaded books as covers', (tester) async {
    repository.downloadedBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق', author: 'منصور'),
      testMaktabaBook(id: 'b2', title: 'الفقه', author: 'النووي'),
    ];

    await pumpMaktabaView(tester, const MaktabaMyBooksView());

    expect(find.text(AppStrings.maktabaMyBooks), findsOneWidget);
    expect(find.text(AppStrings.maktabaBooksCount(2)), findsOneWidget);
    expect(find.byType(MaktabaCoverCard), findsNWidgets(2));
  });

  testWidgets('shows the saved list before the refresh completes', (
    tester,
  ) async {
    final books = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق', author: 'منصور'),
    ];
    // The list was resolved earlier this session; the refresh is still pending.
    repository.downloadedSnapshot = books;
    final pending = repository.downloadedCompleter =
        Completer<Result<List<BookEntity>>>();
    addTearDown(() {
      if (!pending.isCompleted) {
        pending.complete(const Success(<BookEntity>[]));
      }
    });

    await pumpMaktabaView(tester, const MaktabaMyBooksView());

    expect(find.byType(MaktabaCoverCard), findsOneWidget);
    expect(find.text(AppStrings.maktabaMyBooksEmpty), findsNothing);
  });

  testWidgets('explains the empty state before the first download', (
    tester,
  ) async {
    await pumpMaktabaView(tester, const MaktabaMyBooksView());

    expect(find.text(AppStrings.maktabaMyBooksEmpty), findsOneWidget);
    expect(find.byType(MaktabaCoverCard), findsNothing);
  });
}
