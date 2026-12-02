import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/use_cases/search_maktaba_books_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_search/maktaba_search_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_search_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository();
    sl.registerFactory<MaktabaSearchCubit>(
      () => MaktabaSearchCubit(SearchMaktabaBooksUseCase(repository)),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('starts with the search intro', (tester) async {
    await pumpMaktabaView(tester, const MaktabaSearchView());

    expect(find.text(AppStrings.maktabaSearch), findsNWidgets(2));
    expect(find.text(AppStrings.maktabaSearchIntro), findsOneWidget);
    expect(find.byType(AppTextField), findsOneWidget);
    expectNoExtraScroll(tester, reason: 'search intro must not scroll');
  });

  testWidgets('typing shows the matching books', (tester) async {
    repository.searchResults = <BookEntity>[
      testMaktabaBook(id: 'a', title: 'تفسير ابن كثير', category: 'tafsir'),
    ];
    await pumpMaktabaView(tester, const MaktabaSearchView());

    await tester.enterText(find.byType(AppTextField), 'ابن كثير');
    await _settle(tester);

    expect(find.byType(MaktabaCoverCard), findsOneWidget);
    expect(find.text('تفسير ابن كثير'), findsOneWidget);
    expect(find.text(AppStrings.maktabaSearchResults(1)), findsOneWidget);
    expect(find.byTooltip(AppStrings.maktabaClear), findsOneWidget);
  });

  testWidgets('an empty result shows the empty state', (tester) async {
    await pumpMaktabaView(tester, const MaktabaSearchView());

    await tester.enterText(find.byType(AppTextField), 'لا يوجد');
    await _settle(tester);

    expect(find.text(AppStrings.maktabaNoResults), findsOneWidget);
    expectNoExtraScroll(tester, reason: 'search empty state must not scroll');
  });

  testWidgets('a failure shows the message and retry searches again', (
    tester,
  ) async {
    var calls = 0;
    repository.onSearch = (query) async {
      calls++;
      return const FailureResult(CacheFailure(message: 'search down'));
    };
    await pumpMaktabaView(tester, const MaktabaSearchView());

    await tester.enterText(find.byType(AppTextField), 'فقه');
    await _settle(tester);

    expect(find.text('search down'), findsOneWidget);
    expect(calls, 1);
    expectNoExtraScroll(tester, reason: 'search error state must not scroll');

    await tester.tap(find.text(AppStrings.tryAgain));
    await _settle(tester);

    expect(calls, 2);
  });

  testWidgets('the clear action resets the query', (tester) async {
    repository.searchResults = <BookEntity>[
      testMaktabaBook(id: 'a', title: 'كتاب'),
    ];
    await pumpMaktabaView(tester, const MaktabaSearchView());

    await tester.enterText(find.byType(AppTextField), 'كتاب');
    await _settle(tester);
    expect(find.byType(MaktabaCoverCard), findsOneWidget);

    await tester.tap(find.byTooltip(AppStrings.maktabaClear));
    await _settle(tester);

    expect(find.text(AppStrings.maktabaSearchIntro), findsOneWidget);
    expect(find.byType(MaktabaCoverCard), findsNothing);
  });
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}
