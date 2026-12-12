import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_bookmark_entity.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_bookmarks_sheet.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBookmarksSheet', () {
    late FakeMaktabaRepository repository;

    setUp(() {
      repository = FakeMaktabaRepository(
        recent: <BookEntity>[hadithBook()],
        bookmarks: <MaktabaBookmarkEntity>[
          const MaktabaBookmarkEntity(
            bookId: 'ara-bukhari',
            bookTitle: 'صحيح البخاري',
            pageNumber: 3,
            offset: 60,
          ),
        ],
      );
      repository.positions['ara-bukhari'] = const MaktabaReadingPositionEntity(
        sectionNumber: 1,
        offset: 40,
        progress: 0.4,
      );
      registerMaktabaTestDependencies(repository);
    });

    tearDown(GetIt.instance.reset);

    Future<void> pumpSheet(WidgetTester tester) async {
      await tester.pumpWidget(
        localeApp(home: const Scaffold(body: MaktabaBookmarksSheet())),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('«طي» is the first control', (tester) async {
      await pumpSheet(tester);

      expect(find.text(AppStrings.maktabaCollapse), findsOneWidget);
    });

    testWidgets('shows the «أكمل قراءة» card and the grouped bookmarks', (
      tester,
    ) async {
      await pumpSheet(tester);

      expect(find.text(AppStrings.maktabaContinueReading), findsOneWidget);
      expect(find.text('صحيح البخاري'), findsWidgets);
      expect(find.text(AppStrings.maktabaBookmarkPage(3)), findsOneWidget);
    });

    testWidgets('removing a bookmark drops it from the sheet', (tester) async {
      await pumpSheet(tester);

      await tester.tap(find.bySemanticsLabel(AppStrings.delete).first);
      await tester.pumpAndSettle();

      expect(repository.bookmarkRemoveCalls, 1);
      expect(find.text(AppStrings.maktabaBookmarkPage(3)), findsNothing);
      expect(find.text(AppStrings.maktabaBookmarksEmpty), findsOneWidget);
    });

    testWidgets('an empty sheet explains how to add a bookmark', (
      tester,
    ) async {
      repository.bookmarks = <MaktabaBookmarkEntity>[];
      await pumpSheet(tester);

      expect(find.text(AppStrings.maktabaBookmarksEmpty), findsOneWidget);
      expect(find.text(AppStrings.maktabaBookmarksHint), findsOneWidget);
    });
  });
}
