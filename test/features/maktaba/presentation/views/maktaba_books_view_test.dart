import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_books_view.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_row.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBooksView', () {
    late FakeMaktabaRepository repository;

    setUp(() {
      repository = FakeMaktabaRepository(recent: <BookEntity>[]);
      registerMaktabaTestDependencies(repository);
    });

    tearDown(GetIt.instance.reset);

    Future<void> pumpView(WidgetTester tester) async {
      await tester.pumpWidget(localeApp(home: const MaktabaBooksView()));
      await tester.pumpAndSettle();
    }

    testWidgets('shows «كتبي», «الكل» and the categories', (tester) async {
      await pumpView(tester);

      expect(find.text(AppStrings.maktabaMyBooks), findsOneWidget);
      expect(find.text(AppStrings.maktabaAllBooks), findsOneWidget);
      expect(find.text(AppStrings.maktabaCategoryHadith), findsOneWidget);
    });

    for (final width in <double>[320, 390]) {
      for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
        testWidgets('every category chip reads in full at ${width.toInt()} '
            'in ${mode.name}', (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            localeApp(
              home: const MaktabaBooksView(),
              themeMode: mode,
              darkTheme: AppTheme.dark,
            ),
          );
          await tester.pumpAndSettle();

          for (final label in <String>[
            AppStrings.maktabaMyBooks,
            AppStrings.maktabaAllBooks,
            AppStrings.maktabaCategoryHadith,
            AppStrings.maktabaCategoryAqeedah,
          ]) {
            final finder = find.text(label);
            expect(finder, findsOneWidget, reason: label);
            // The row scrolls sideways, so bring the chip in before judging
            // whether it is cut.
            await tester.ensureVisible(finder);
            await tester.pumpAndSettle();

            final paragraph = tester.renderObject<RenderParagraph>(finder);
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '"$label" is cut off',
            );
            final rect = tester.getRect(finder);
            expect(rect.left, greaterThanOrEqualTo(0), reason: label);
            expect(rect.right, lessThanOrEqualTo(width), reason: label);
          }
        });
      }
    }

    testWidgets(
      'the filter row is one line tall and the books open on screen',
      (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          localeApp(
            home: const MaktabaBooksView(),
            themeMode: ThemeMode.light,
            darkTheme: AppTheme.dark,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.maktabaAllBooks));
        await tester.pumpAndSettle();

        final row = find.byType(SingleChildScrollView);
        expect(row, findsOneWidget, reason: 'only the filter row scrolls');
        expect(
          tester.getSize(row).height,
          lessThanOrEqualTo(48),
          reason: 'the filter row stays a single line',
        );

        final firstBook = find.byType(MaktabaBookRow).first;
        expect(firstBook, findsOneWidget);
        final rect = tester.getRect(firstBook);
        expect(rect.top, lessThan(844), reason: 'the first book is on screen');
        expect(rect.bottom, lessThanOrEqualTo(844));
      },
    );

    testWidgets('«كتبي» is empty before any book is started', (tester) async {
      await pumpView(tester);

      expect(find.text(AppStrings.maktabaNoStartedBooks), findsOneWidget);
      expect(find.byType(MaktabaBookRow), findsNothing);
    });

    testWidgets('«الكل» lists the whole catalog', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text(AppStrings.maktabaAllBooks));
      await tester.pumpAndSettle();

      expect(find.byType(MaktabaBookRow), findsNWidgets(2));
    });

    testWidgets('one category at a time replaces the list', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text(AppStrings.maktabaCategoryHadith));
      await tester.pumpAndSettle();
      expect(find.byType(MaktabaBookRow), findsOneWidget);
      // The cover and the title column both carry the title.
      expect(find.text('صحيح البخاري'), findsWidgets);

      await tester.tap(find.text(AppStrings.maktabaCategoryAqeedah));
      await tester.pumpAndSettle();
      expect(find.byType(MaktabaBookRow), findsOneWidget);
      expect(find.text('كتاب التوحيد'), findsWidgets);
      expect(
        find.text('صحيح البخاري'),
        findsNothing,
        reason: 'the previous category is gone, not stacked',
      );
    });

    testWidgets('the search is scoped to the selected category', (
      tester,
    ) async {
      await pumpView(tester);
      await tester.tap(find.text(AppStrings.maktabaCategoryHadith));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'التوحيد');
      await tester.pumpAndSettle();

      expect(find.byType(MaktabaBookRow), findsNothing);
      expect(find.text(AppStrings.maktabaNoBooks), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'البخاري');
      await tester.pumpAndSettle();
      expect(find.byType(MaktabaBookRow), findsOneWidget);
    });

    testWidgets('an unreadable catalog shows the offline state and retries', (
      tester,
    ) async {
      repository.failCatalog = true;
      await pumpView(tester);

      expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);

      repository.failCatalog = false;
      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.maktabaMyBooks), findsOneWidget);
    });
  });
}
