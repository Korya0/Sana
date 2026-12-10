import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/router/app_route_observer.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_categories_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_recent_books_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_home/maktaba_home_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_home_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_category_tile.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

const _booksKey = Key('maktaba-books-destination');
const _searchKey = Key('maktaba-search-destination');
const _settingsKey = Key('maktaba-settings-destination');
const _detailsKey = Key('maktaba-details-destination');

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..categories = const <MaktabaCategoryEntity>[
        MaktabaCategoryEntity(category: 'fiqh', count: 2),
        MaktabaCategoryEntity(category: 'hadith', count: 1),
      ];
    sl.registerFactory<MaktabaHomeCubit>(
      () => MaktabaHomeCubit(
        GetMaktabaCategoriesUseCase(repository),
        GetMaktabaRecentBooksUseCase(repository),
        GetMaktabaSettingsUseCase(repository),
        UpdateMaktabaSettingsUseCase(repository),
      ),
    );
    sl.registerFactory<MarkMaktabaBookOpenedUseCase>(
      () => MarkMaktabaBookOpenedUseCase(repository),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('shows the total and one tile per category', (tester) async {
    await pumpMaktabaView(tester, const MaktabaHomeView());

    expect(find.text(AppStrings.maktabaFullTitle), findsOneWidget);
    expect(find.text(AppStrings.maktabaTotalBooks(3)), findsOneWidget);
    expect(find.byType(MaktabaCategoryTile), findsNWidgets(2));
    expect(find.text(AppStrings.maktabaCategoryFiqh), findsOneWidget);
    expect(find.text(AppStrings.maktabaBooksCount(2)), findsOneWidget);
    expect(find.text(AppStrings.maktabaContinueReading), findsNothing);
    expect(find.byType(MaktabaCoverCard), findsNothing);
    expectNoExtraScroll(tester, reason: 'home must not scroll when it fits');
  });

  testWidgets('the total card has a close action that removes it for good', (
    tester,
  ) async {
    await pumpMaktabaView(tester, const MaktabaHomeView());
    expect(find.text(AppStrings.maktabaTotalBooks(3)), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(AppStrings.maktabaTotalBooks(3)), findsNothing);
    expect(repository.settings.hideHomeTotal, isTrue);

    // Re-entering the home reads the saved choice and keeps the card hidden.
    await pumpMaktabaView(tester, const MaktabaHomeView());
    expect(find.text(AppStrings.maktabaTotalBooks(3)), findsNothing);
  });

  testWidgets('the total card stays hidden when already removed', (
    tester,
  ) async {
    repository.settings = const MaktabaSettingsEntity(hideHomeTotal: true);

    await pumpMaktabaView(tester, const MaktabaHomeView());

    expect(find.text(AppStrings.maktabaTotalBooks(3)), findsNothing);
    expect(find.byTooltip(AppStrings.close), findsNothing);
  });

  testWidgets('shows the recent row once a book has been opened', (
    tester,
  ) async {
    repository.recentBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق', author: 'منصور'),
      testMaktabaBook(id: 'b2', title: 'الفقه', author: 'النووي'),
    ];

    await pumpMaktabaView(tester, const MaktabaHomeView());

    expect(find.text(AppStrings.maktabaContinueReading), findsOneWidget);
    expect(find.byType(MaktabaCoverCard), findsNWidgets(2));
    expect(find.text('الرحيق'), findsOneWidget);
    expect(find.text('منصور'), findsOneWidget);
  });

  testWidgets('the recent row shows at most ten books', (tester) async {
    repository.recentBooks = <BookEntity>[
      for (var index = 0; index < 12; index++)
        testMaktabaBook(id: 'b$index', title: 'كتاب $index'),
    ];

    // Wide surface so the whole lazy row fits and builds its ten covers.
    await pumpMaktabaView(
      tester,
      const MaktabaHomeView(),
      size: const Size(1400, 900),
    );

    expect(find.byType(MaktabaCoverCard), findsNWidgets(10));
    expect(find.text('كتاب 11'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a recent cover opens the details without recording it', (
    tester,
  ) async {
    repository.recentBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق'),
    ];

    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.text('الرحيق'));
    await tester.pumpAndSettle();

    expect(find.byKey(_detailsKey), findsOneWidget);
    expect(repository.markedOpenedIds, isNot(contains('b1')));
  });

  testWidgets('returning to the home shows a just-read book in the recent row', (
    tester,
  ) async {
    await pumpMaktabaRouter(tester, _router());
    expect(find.text(AppStrings.maktabaContinueReading), findsNothing);

    // Leave the home, then simulate the reader recording a book underneath it.
    await tester.tap(find.byTooltip(AppStrings.maktabaSearch));
    await tester.pumpAndSettle();
    expect(find.byKey(_searchKey), findsOneWidget);
    repository.recentBooks = <BookEntity>[
      testMaktabaBook(id: 'b1', title: 'الرحيق'),
    ];

    Navigator.of(tester.element(find.byKey(_searchKey))).pop();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaContinueReading), findsOneWidget);
    expect(find.text('الرحيق'), findsOneWidget);
  });

  testWidgets('tapping a category opens its books list', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.text(AppStrings.maktabaCategoryFiqh));
    await tester.pumpAndSettle();

    expect(find.byKey(_booksKey), findsOneWidget);
    expect(find.text('fiqh'), findsOneWidget);
  });

  testWidgets('the search action opens the global search', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.byTooltip(AppStrings.maktabaSearch));
    await tester.pumpAndSettle();

    expect(find.byKey(_searchKey), findsOneWidget);
  });

  testWidgets('the settings action opens the library settings', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.byTooltip(AppStrings.maktabaSettings));
    await tester.pumpAndSettle();

    expect(find.byKey(_settingsKey), findsOneWidget);
  });

  testWidgets('a failure shows the message and retry reloads', (tester) async {
    repository.failure = const CacheFailure(message: 'library down');
    await pumpMaktabaView(tester, const MaktabaHomeView());

    expect(find.text('library down'), findsOneWidget);
    expect(repository.categoriesCalls, 1);
    expectNoExtraScroll(
      tester,
      reason: 'home error state must not scroll',
    );

    await tester.tap(find.text(AppStrings.tryAgain));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.categoriesCalls, 2);
  });
}

GoRouter _router() => GoRouter(
  initialLocation: AppRoutes.maktabaView,
  observers: [AppRouteObserver.instance],
  routes: [
    GoRoute(
      path: AppRoutes.maktabaView,
      builder: (context, state) => const MaktabaHomeView(),
    ),
    GoRoute(
      path: AppRoutes.maktabaBooksView,
      builder: (context, state) => Scaffold(
        body: Text(
          state.pathParameters[AppRoutes.categoryParam] ?? '',
          key: _booksKey,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaSearchView,
      builder: (context, state) =>
          const Scaffold(body: Text('search', key: _searchKey)),
    ),
    GoRoute(
      path: AppRoutes.maktabaSettingsView,
      builder: (context, state) =>
          const Scaffold(body: Text('settings', key: _settingsKey)),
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
