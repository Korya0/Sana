import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/inputs/app_text_field.dart';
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
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_passage_card.dart';

import '../../helpers/fake_maktaba_repository.dart';
import '../../../../helpers/scroll_assertions.dart';
import 'maktaba_view_harness.dart';

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..book = testMaktabaBook(
        id: 'fiqh.one',
        title: 'كتاب الفقه',
        author: 'الفقيه',
      )
      ..content = ParsedBookEntity(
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
    sl.registerLazySingleton<GetMaktabaSettingsUseCase>(
      () => GetMaktabaSettingsUseCase(repository),
    );
    sl.registerFactory<MaktabaReaderCubit>(
      () => MaktabaReaderCubit(
        FindMaktabaBookUseCase(repository),
        GetMaktabaBookContentUseCase(repository),
        GetMaktabaHadithSectionsUseCase(repository),
        GetMaktabaHadithSectionUseCase(repository),
        GetMaktabaReadingPositionUseCase(repository),
        SaveMaktabaReadingPositionUseCase(repository),
      ),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('renders an OpenITI book and its passages', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    expect(find.text('كتاب الفقه'), findsOneWidget);
    expect(find.byType(MaktabaPassageCard), findsNWidgets(3));
    expect(find.text('الطهارة واجبة'), findsOneWidget);
    expect(find.text('الصلاة عماد الدين'), findsOneWidget);
    expect(find.byType(AppTextField), findsNothing);
  });

  testWidgets('renders cached text without an async content read', (
    tester,
  ) async {
    final cachedBook = repository.book!;
    final cachedContent = repository.content!;
    repository
      ..book = null
      ..snapshotBook = cachedBook
      ..snapshotContent = cachedContent;

    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    expect(find.byType(MaktabaPassageCard), findsNWidgets(3));
    expect(find.text('الطهارة واجبة'), findsOneWidget);
    expect(repository.loadContentCalls, 0);
  });

  testWidgets('reopens at the saved scroll offset', (tester) async {
    repository
      ..content = ParsedBookEntity(
        passages: List<PassageEntity>.generate(
          40,
          (index) => testMaktabaPassage(
            section: 'باب الطهارة',
            reference: '1:${index + 1}',
            text: 'نص رقم ${index + 1}',
          ),
        ),
        sections: const <BookSectionEntity>[
          BookSectionEntity(name: 'باب الطهارة', count: 40),
        ],
      )
      ..positions['fiqh.one'] = const MaktabaReadingPositionEntity(
        section: 'باب الطهارة',
        offset: 900,
      );

    await pumpMaktabaRouter(tester, _router('fiqh.one'));
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, closeTo(900, 1));
  });

  testWidgets('leaving the reader keeps the current position', (tester) async {
    repository.content = ParsedBookEntity(
      passages: List<PassageEntity>.generate(
        40,
        (index) => testMaktabaPassage(
          section: 'باب الطهارة',
          reference: '1:${index + 1}',
          text: 'نص رقم ${index + 1}',
        ),
      ),
      sections: const <BookSectionEntity>[
        BookSectionEntity(name: 'باب الطهارة', count: 40),
      ],
    );
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  context.push(AppRoutes.maktabaReaderPath('fiqh.one')),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.maktabaReaderView,
          builder: (context, state) => MaktabaReaderView(
            bookId: state.pathParameters[AppRoutes.bookIdParam] ?? '',
          ),
        ),
      ],
    );
    await pumpMaktabaRouter(tester, router);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(MaktabaPassageCard).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    final offset = scrollable.position.pixels;
    expect(offset, greaterThan(0));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(repository.positions['fiqh.one']?.offset, closeTo(offset, 1));
  });

  testWidgets('in-book search filters the passages', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    await tester.tap(find.byTooltip(AppStrings.maktabaReaderSearch));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextField), 'الماء');
    await tester.pump();

    expect(find.byType(MaktabaPassageCard), findsOneWidget);
    expect(find.text('الماء طهور'), findsOneWidget);

    await tester.enterText(find.byType(AppTextField), 'لا يوجد');
    await tester.pump();
    expect(find.text(AppStrings.maktabaReaderEmpty), findsOneWidget);
  });

  testWidgets('the section sheet filters and the whole book restores', (
    tester,
  ) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    await tester.tap(
      find.byTooltip(AppStrings.maktabaSectionsSheetTitle),
    );
    await tester.pumpAndSettle();
    expect(find.text('باب الصلاة'), findsOneWidget);

    await tester.tap(find.text('باب الصلاة'));
    await tester.pumpAndSettle();

    expect(find.byType(MaktabaPassageCard), findsOneWidget);
    expect(find.text('الصلاة عماد الدين'), findsOneWidget);

    await tester.tap(find.text(AppStrings.maktabaSectionAll));
    await tester.pumpAndSettle();

    expect(find.byType(MaktabaPassageCard), findsNWidgets(3));
  });

  testWidgets('renders a hadith section and switches sections', (
    tester,
  ) async {
    repository
      ..book = testMaktabaBook(
        id: 'ara-nawawi',
        title: 'الأربعون النووية',
        kind: BookKind.hadith,
      )
      ..hadithSections = const <HadithSectionEntity>[
        HadithSectionEntity(number: 1, title: 'Revelation'),
        HadithSectionEntity(number: 2, title: 'Belief'),
      ]
      ..sectionPassages = <PassageEntity>[
        testMaktabaPassage(
          section: 'Revelation',
          reference: '1',
          text: 'حديث أول',
          note: 'Sahih',
        ),
      ];

    await pumpMaktabaRouter(tester, _router('ara-nawawi'));

    expect(find.text('Revelation'), findsOneWidget);
    expect(find.text('حديث أول'), findsOneWidget);
    expect(find.text('Sahih'), findsOneWidget);

    await tester.tap(
      find.byTooltip(AppStrings.maktabaSectionsSheetTitle),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belief'));
    await tester.pumpAndSettle();

    expect(find.text('Belief'), findsOneWidget);
    expect(repository.hadithSectionCalls, 2);
  });

  testWidgets('the info sheet shows the source details', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    await tester.tap(find.byTooltip(AppStrings.maktabaInfo));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaInfoAuthor('الفقيه')), findsOneWidget);
    expect(find.text(AppStrings.maktabaInfoSource('test')), findsOneWidget);
  });

  testWidgets('a failure shows the message and retry', (tester) async {
    repository.failure = const NetworkFailure(message: 'download failed');

    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    expect(find.text('download failed'), findsOneWidget);
    expect(find.text(AppStrings.tryAgain), findsOneWidget);
    expectNoExtraScroll(tester, reason: 'reader error state must not scroll');
  });
}

GoRouter _router(String bookId) => GoRouter(
  initialLocation: AppRoutes.maktabaReaderPath(bookId),
  routes: [
    GoRoute(
      path: AppRoutes.maktabaReaderView,
      builder: (context, state) => MaktabaReaderView(
        bookId: state.pathParameters[AppRoutes.bookIdParam] ?? '',
      ),
    ),
  ],
);
