import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/di/app_injector.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/widgets/buttons/app_secondary_button.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/use_cases/delete_maktaba_book_download_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/download_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/find_maktaba_book_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_book_content_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/get_maktaba_reading_position_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/is_maktaba_book_downloaded_use_case.dart';
import 'package:sana/features/maktaba/domain/use_cases/mark_maktaba_book_opened_use_case.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_book_details/maktaba_book_details_cubit.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_book_details_view.dart';

import '../../helpers/fake_maktaba_repository.dart';
import 'maktaba_view_harness.dart';

const _readerKey = Key('maktaba-reader-destination');
const _tafsirSurahsKey = Key('maktaba-tafsir-surahs-destination');
const _tafsirReaderKey = Key('maktaba-tafsir-reader-destination');

void main() {
  late FakeMaktabaRepository repository;

  setUp(() {
    repository = FakeMaktabaRepository()
      ..book = testMaktabaBook(id: 'b', title: 'باب');
    sl.registerFactory<MaktabaBookDetailsCubit>(
      () => MaktabaBookDetailsCubit(
        FindMaktabaBookUseCase(repository),
        IsMaktabaBookDownloadedUseCase(repository),
        DownloadMaktabaBookUseCase(repository),
        DeleteMaktabaBookDownloadUseCase(repository),
        GetMaktabaReadingPositionUseCase(repository),
        GetMaktabaBookContentUseCase(repository),
      ),
    );
    sl.registerFactory<MarkMaktabaBookOpenedUseCase>(
      () => MarkMaktabaBookOpenedUseCase(repository),
    );
    sl.registerFactory<GetMaktabaReadingPositionUseCase>(
      () => GetMaktabaReadingPositionUseCase(repository),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets('renders a resolved local book without an async lookup', (
    tester,
  ) async {
    final book = testMaktabaBook(id: 'b', title: 'كتاب محفوظ');
    repository
      ..book = null
      ..snapshotBook = book
      ..downloadedIds.add('b');

    await pumpMaktabaRouter(tester, _router());

    expect(find.text('كتاب محفوظ'), findsWidgets);
    expect(find.text(AppStrings.maktabaSavedOnDevice), findsOneWidget);
  });

  testWidgets('reading an OpenITI book opens the reader', (tester) async {
    await pumpMaktabaRouter(tester, _router());

    await tester.tap(find.text(AppStrings.maktabaRead));
    await tester.pumpAndSettle();

    expect(find.byKey(_readerKey), findsOneWidget);
    expect(repository.markedOpenedIds, contains('b'));
  });

  testWidgets('reading a hadith book opens the reader', (tester) async {
    repository.book = testMaktabaBook(
      id: 'h',
      title: 'حديث',
      kind: BookKind.hadith,
    );
    await pumpMaktabaRouter(tester, _router(bookId: 'h'));

    await tester.tap(find.text(AppStrings.maktabaRead));
    await tester.pumpAndSettle();

    expect(find.byKey(_readerKey), findsOneWidget);
    expect(repository.markedOpenedIds, contains('h'));
  });

  testWidgets('reading a tafsir resumes its last saved surah', (tester) async {
    repository
      ..book = testMaktabaBook(
        id: 't',
        title: 'تفسير',
        kind: BookKind.tafsir,
        reference: 'slug',
      )
      ..positions['tafsir:slug'] = const MaktabaReadingPositionEntity(
        surah: 5,
        offset: 120,
      );
    await pumpMaktabaRouter(tester, _router(bookId: 't'));

    await tester.tap(find.text(AppStrings.maktabaContinueReading));
    await tester.pumpAndSettle();

    expect(find.byKey(_tafsirReaderKey), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(repository.markedOpenedIds, contains('t'));
  });

  testWidgets('a hadith book can be downloaded and deleted', (tester) async {
    repository.book = testMaktabaBook(
      id: 'h',
      title: 'حديث',
      kind: BookKind.hadith,
    );
    await pumpMaktabaRouter(tester, _router(bookId: 'h'));

    await tester.tap(find.byType(AppSecondaryButton));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaDeleteDownload), findsOneWidget);
    expect(repository.downloadedIds, contains('h'));

    await tester.tap(find.byType(AppSecondaryButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.maktabaDeleteDownload).last);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaDownload), findsOneWidget);
    expect(repository.downloadedIds, isNot(contains('h')));
  });

  testWidgets('a tafsir asks before downloading the whole book', (
    tester,
  ) async {
    repository.book = testMaktabaBook(
      id: 't',
      title: 'تفسير',
      kind: BookKind.tafsir,
      reference: 'slug',
    );
    await pumpMaktabaRouter(tester, _router(bookId: 't'));

    await tester.tap(find.byType(AppSecondaryButton));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaTafsirDownloadTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.maktabaDownload).last);
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.maktabaDeleteDownload), findsOneWidget);
    expect(repository.downloadedIds, contains('t'));
  });
}

GoRouter _router({String bookId = 'b'}) => GoRouter(
  initialLocation: AppRoutes.maktabaBookDetailsPath(bookId),
  routes: [
    GoRoute(
      path: AppRoutes.maktabaBookDetailsView,
      builder: (context, state) => MaktabaBookDetailsView(
        bookId: state.pathParameters[AppRoutes.bookIdParam] ?? '',
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaReaderView,
      builder: (context, state) => Scaffold(
        body: Text(
          state.pathParameters[AppRoutes.bookIdParam] ?? '',
          key: _readerKey,
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaTafsirSurahsView,
      builder: (context, state) => const Scaffold(
        body: Text('surahs', key: _tafsirSurahsKey),
      ),
    ),
    GoRoute(
      path: AppRoutes.maktabaTafsirView,
      builder: (context, state) => Scaffold(
        body: Text(
          state.pathParameters[AppRoutes.surahNumberParam] ?? '',
          key: _tafsirReaderKey,
        ),
      ),
    ),
  ],
);
