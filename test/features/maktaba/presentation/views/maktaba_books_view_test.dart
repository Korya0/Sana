import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_books/maktaba_books_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_books_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

const _detailsKey = Key('maktaba-details-destination');

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..books = <BookEntity>[
        testMaktabaBook(id: 'b', title: 'باب', author: 'زايد'),
        testMaktabaBook(id: 'a', title: 'ألف', author: 'بكر'),
      ];
    sl.registerFactory<MaktabaBooksCubit>(
      () => MaktabaBooksCubit(GetMaktabaBooksUseCase(repository)),
    );
    sl.registerFactory<MarkMaktabaBookOpenedUseCase>(
      () => MarkMaktabaBookOpenedUseCase(repository),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('shows the category title, count and cover grid', (tester) async {
    await pumpMaktabaView(
      tester,
      const MaktabaBooksView(categoryKey: 'fiqh'),
    );

    // The app bar title plus the category label on each of the two covers.
    expect(find.text(AppStrings.maktabaCategoryFiqh), findsNWidgets(3));
    expect(find.text(AppStrings.maktabaBooksCount(2)), findsOneWidget);
    expect(find.byType(MaktabaCoverCard), findsNWidgets(2));
    expect(find.text('ألف'), findsOneWidget);
    expect(find.text('باب'), findsOneWidget);
    expectNoExtraScroll(
      tester,
      reason: 'books list must not scroll when it fits',
    );
  });

  testWidgets('typing filters the list live', (tester) async {
    await pumpMaktabaView(
      tester,
      const MaktabaBooksView(categoryKey: 'fiqh'),
    );

    await tester.enterText(find.byType(AppTextField), 'ألف');
    await tester.pump();

    expect(find.byType(MaktabaCoverCard), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MaktabaCoverCard),
        matching: find.text('ألف'),
      ),
      findsOneWidget,
    );
    expect(find.text(AppStrings.maktabaSearchResults(1)), findsOneWidget);
  });

  testWidgets('shows the empty state when nothing matches', (tester) async {
    repository.books = <BookEntity>[
      testMaktabaBook(id: 'b', title: 'باب'),
    ];
    await pumpMaktabaView(
      tester,
      const MaktabaBooksView(categoryKey: 'fiqh'),
    );

    await tester.enterText(find.byType(AppTextField), 'لا يوجد');
    await tester.pump();

    expect(find.text(AppStrings.maktabaNoBooks), findsOneWidget);
    expectNoExtraScroll(
      tester,
      reason: 'books empty state must not scroll',
    );
  });

  testWidgets('a failure shows the message', (tester) async {
    repository.failure = const CacheFailure(message: 'books down');

    await pumpMaktabaView(
      tester,
      const MaktabaBooksView(categoryKey: 'fiqh'),
    );

    expect(find.text('books down'), findsOneWidget);
    expect(find.text(AppStrings.tryAgain), findsOneWidget);
    expectNoExtraScroll(tester, reason: 'books error state must not scroll');
  });

  testWidgets('the sort sheet reorders the books by title', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.byTooltip(AppStrings.maktabaSort));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.maktabaSortByTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.maktabaSortByTitle));
    await tester.pumpAndSettle();

    final titles = tester
        .widgetList<MaktabaCoverCard>(find.byType(MaktabaCoverCard))
        .map((cover) => cover.book.title)
        .toList();
    expect(titles, <String>['ألف', 'باب']);
  });

  testWidgets('tapping a cover opens the details without recording the book', (
    tester,
  ) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.text('باب'));
    await tester.pumpAndSettle();

    expect(find.byKey(_detailsKey), findsOneWidget);
    expect(repository.markedOpenedIds, isNot(contains('b')));
  });

  for (final kind in <BookKind>[BookKind.hadith, BookKind.tafsir]) {
    testWidgets('tapping a ${kind.name} cover opens its details', (
      tester,
    ) async {
      repository.books = <BookEntity>[
        testMaktabaBook(id: 'k', title: 'كتاب', kind: kind),
      ];

      await pumpMaktabaRouter(tester, _router());

      await tester.tap(find.text('كتاب'));
      await tester.pumpAndSettle();

      expect(find.byKey(_detailsKey), findsOneWidget);
      expect(repository.markedOpenedIds, isNot(contains('k')));
    });
  }
}

GoRouter _router() => GoRouter(
  initialLocation: AppRoutes.maktabaBooksPath('fiqh'),
  routes: [
    GoRoute(
      path: AppRoutes.maktabaBooksView,
      builder: (context, state) => MaktabaBooksView(
        categoryKey: state.pathParameters[AppRoutes.categoryParam] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaBookDetailsView,
      builder: (context, state) => Scaffold(
        body: Text(
          state.pathParameters[AppRoutes.bookIdParam] ?? '',
          key: _detailsKey,
        ),
      ),
    ),
  ],
);
