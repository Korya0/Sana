import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_reading_position_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_chapter.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_sheets.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaDetailsSheet', () {
    late FakeMaktabaRepository repository;
    MaktabaReaderChapter? picked;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
      picked = null;
    });

    tearDown(GetIt.instance.reset);

    Future<void> pumpAndOpen(WidgetTester tester, String bookId) async {
      await tester.pumpWidget(
        localeApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async {
                    picked = await MaktabaSheets.showDetails(context, bookId);
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('«طي» is the first control and the header follows', (
      tester,
    ) async {
      await pumpAndOpen(tester, 'book-1');

      final fold = tester.getRect(find.text(AppStrings.maktabaCollapse));
      final title = tester.getRect(find.text('كتاب التوحيد').first);
      expect(fold.top, lessThan(title.top));
      // The author shows in the header and again under the tree root.
      expect(find.text('ابن عبد الوهاب'), findsWidgets);
      expect(find.text(AppStrings.maktabaAuthorDeath(1206)), findsWidgets);
    });

    testWidgets('the tree expands to its chapters with counts', (tester) async {
      await pumpAndOpen(tester, 'book-1');

      await tester.tap(find.text('كتاب التوحيد').last);
      await tester.pumpAndSettle();

      expect(find.text('باب فضل التوحيد'), findsOneWidget);
      expect(find.text('1'), findsWidgets, reason: 'the chapter count shows');
    });

    testWidgets('picking a باب closes the sheet with that chapter', (
      tester,
    ) async {
      repository.positions['book-1'] = const MaktabaReadingPositionEntity(
        section: 'كتاب التوحيد',
        offset: 3,
      );
      await pumpAndOpen(tester, 'book-1');

      await tester.tap(find.text('كتاب التوحيد').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('باب فضل التوحيد').first);
      await tester.pumpAndSettle();

      expect(picked, isNotNull);
      expect(picked!.name, 'باب فضل التوحيد');
    });

    testWidgets('a failed content fetch shows the error with a retry', (
      tester,
    ) async {
      repository.failContent = true;
      await pumpAndOpen(tester, 'book-1');

      expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);

      repository.failContent = false;
      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.maktabaSectionsTitle), findsOneWidget);
    });
  });
}
