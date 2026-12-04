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
import 'package:sana/features/maktaba/domain/entities/maktaba_settings_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_section_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_hadith_sections_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/save_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/update_maktaba_settings_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_cubit.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

import '../../helpers/fake_maktaba_repository.dart';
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
    sl
      ..registerLazySingleton<GetMaktabaSettingsUseCase>(
        () => GetMaktabaSettingsUseCase(repository),
      )
      ..registerLazySingleton<UpdateMaktabaSettingsUseCase>(
        () => UpdateMaktabaSettingsUseCase(repository),
      )
      ..registerFactory<MaktabaReaderCubit>(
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

  testWidgets('renders an OpenITI book as a paper page', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    expect(find.text('كتاب الفقه'), findsWidgets);
    expect(find.byType(MaktabaPaperPage), findsOneWidget);
    expect(find.text('الطهارة واجبة'), findsOneWidget);
    expect(find.text('الصلاة عماد الدين'), findsOneWidget);
    // Whole-book view prints the page number in the footer.
    expect(find.text('1'), findsOneWidget);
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

    expect(find.text('الطهارة واجبة'), findsOneWidget);
    expect(repository.loadContentCalls, 0);
  });

  testWidgets('the mode toggle switches to continuous pages', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    expect(find.byType(PageView), findsOneWidget);
    expect(find.byType(ListView), findsNothing);

    await tester.tap(
      find.byTooltip(AppStrings.maktabaReaderModeContinuous),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(repository.settings.readerMode, MaktabaReaderMode.continuous);

    await tester.tap(find.byTooltip(AppStrings.maktabaReaderModePaged));
    await tester.pumpAndSettle();

    expect(find.byType(PageView), findsOneWidget);
    expect(repository.settings.readerMode, MaktabaReaderMode.paged);
  });

  testWidgets('reopens at the page that contains the saved offset', (
    tester,
  ) async {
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

    final pageView = tester.widget<PageView>(find.byType(PageView));
    final pages = pageView.childrenDelegate.estimatedChildCount!;
    expect(pages, greaterThan(1));
    expect(pageView.controller!.page, closeTo(pages - 1, 0.01));
  });

  testWidgets('leaving the reader keeps the current page position', (
    tester,
  ) async {
    repository.settings = const MaktabaSettingsEntity(
      readerMode: MaktabaReaderMode.continuous,
    );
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

    expect(find.byType(ListView), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(AppStrings.back));
    await tester.pumpAndSettle();

    expect(repository.positions['fiqh.one']?.offset, greaterThan(0));
  });

  testWidgets('in-book search filters the passages', (tester) async {
    await pumpMaktabaRouter(tester, _router('fiqh.one'));

    await tester.tap(find.byTooltip(AppStrings.maktabaReaderSearch));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(AppTextField), 'الماء');
    await tester.pumpAndSettle();

    expect(find.text('الماء طهور'), findsOneWidget);
    expect(find.text('الطهارة واجبة'), findsNothing);

    await tester.enterText(find.byType(AppTextField), 'لا يوجد');
    await tester.pumpAndSettle();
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
    expect(find.text('باب الصلاة'), findsWidgets);

    await tester.tap(find.text('باب الصلاة').last);
    await tester.pumpAndSettle();

    expect(find.text('الصلاة عماد الدين'), findsOneWidget);
    expect(find.text('الطهارة واجبة'), findsNothing);

    await tester.tap(
      find.byTooltip(AppStrings.maktabaSectionsSheetTitle),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.maktabaSectionAll).last);
    await tester.pumpAndSettle();

    expect(find.text('الطهارة واجبة'), findsOneWidget);
    expect(find.text('الصلاة عماد الدين'), findsOneWidget);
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

    expect(find.text('Revelation'), findsWidgets);
    expect(find.text('حديث أول'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('Sahih'), findsOneWidget);

    await tester.tap(
      find.byTooltip(AppStrings.maktabaSectionsSheetTitle),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Belief').last);
    await tester.pumpAndSettle();

    expect(find.text('Belief'), findsWidgets);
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
    expect(tester.takeException(), isNull);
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
