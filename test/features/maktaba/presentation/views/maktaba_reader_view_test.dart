import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaReaderView', () {
    late FakeMaktabaRepository repository;

    setUp(() {
      repository = FakeMaktabaRepository();
      registerMaktabaTestDependencies(repository);
    });

    tearDown(GetIt.instance.reset);

    Future<void> pumpReader(WidgetTester tester) async {
      await tester.pumpWidget(
        localeApp(home: const MaktabaReaderView(bookId: 'ara-bukhari')),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('renders the text with the باب heading', (tester) async {
      await pumpReader(tester);

      expect(find.textContaining('حديث رقم 1'), findsWidgets);
      expect(find.text('بدء الوحي'), findsWidgets);
    });

    testWidgets('a tap reveals the toolbar and a second tap hides it', (
      tester,
    ) async {
      await pumpReader(tester);

      IgnorePointer toolbar() => tester.widget<IgnorePointer>(
        find
            .ancestor(
              of: find.byType(AppActionToolbar),
              matching: find.byType(IgnorePointer),
            )
            .first,
      );
      expect(toolbar().ignoring, isTrue);

      await tester.tap(find.textContaining('حديث رقم 1').first);
      await tester.pumpAndSettle();
      expect(toolbar().ignoring, isFalse);

      await tester.tap(find.textContaining('حديث رقم 1').first);
      await tester.pumpAndSettle();
      expect(toolbar().ignoring, isTrue);
    });

    testWidgets('the toolbar holds exactly four tools', (tester) async {
      await pumpReader(tester);
      await tester.tap(find.textContaining('حديث رقم 1').first);
      await tester.pumpAndSettle();

      expect(find.byType(AppIconLabelButton), findsNWidgets(4));
      expect(find.text(AppStrings.back), findsOneWidget);
      expect(find.text(AppStrings.maktabaDetails), findsOneWidget);
      expect(find.text(AppStrings.fontSize), findsOneWidget);
      expect(find.text(AppStrings.maktabaBookmark), findsOneWidget);
    });

    testWidgets('the bookmark tool marks the page and shows its state', (
      tester,
    ) async {
      await pumpReader(tester);
      await tester.tap(find.textContaining('حديث رقم 1').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.maktabaBookmark));
      await tester.pumpAndSettle();

      expect(repository.bookmarkSaveCalls, 1);
      expect(find.text(AppStrings.maktabaBookmarkSaved), findsOneWidget);

      await tester.tap(find.text(AppStrings.maktabaBookmarkSaved));
      await tester.pumpAndSettle();

      expect(repository.bookmarkRemoveCalls, 1);
      expect(find.text(AppStrings.maktabaBookmark), findsOneWidget);

      // Let the bookmark snack bars expire so no timer outlives the test.
      await tester.pump(const Duration(seconds: 6));
    });

    for (final width in <double>[320, 390]) {
      for (final mode in <ThemeMode>[ThemeMode.light, ThemeMode.dark]) {
        testWidgets('all four tools read in full at ${width.toInt()} '
            'in ${mode.name}', (tester) async {
          tester.view.physicalSize = Size(width, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            localeApp(
              home: const MaktabaReaderView(bookId: 'ara-bukhari'),
              themeMode: mode,
              darkTheme: AppTheme.dark,
            ),
          );
          // Fixed pumps: a scrolling tool label would never settle.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
          await tester.tap(find.textContaining('حديث رقم 1').first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));

          for (final label in <String>[
            AppStrings.back,
            AppStrings.maktabaDetails,
            AppStrings.fontSize,
            AppStrings.maktabaBookmark,
          ]) {
            final finder = find.descendant(
              of: find.byType(AppActionToolbar),
              matching: find.text(label),
            );
            expect(finder, findsOneWidget, reason: label);
            final paragraph = tester.renderObject<RenderParagraph>(finder);
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '"$label" is cut off',
            );
            final buttonRect = tester.getRect(
              find.ancestor(
                of: finder,
                matching: find.byType(AppIconLabelButton),
              ),
            );
            expect(buttonRect.left, greaterThanOrEqualTo(0), reason: label);
            expect(buttonRect.right, lessThanOrEqualTo(width), reason: label);
            final textRect = tester.getRect(finder);
            expect(
              textRect.left,
              greaterThanOrEqualTo(buttonRect.left - 0.5),
              reason: '"$label" spills out of its tool',
            );
            expect(
              textRect.right,
              lessThanOrEqualTo(buttonRect.right + 0.5),
              reason: '"$label" spills out of its tool',
            );
          }
        });
      }
    }

    testWidgets('no inherited text decoration leaks into the reader', (
      tester,
    ) async {
      // The app-level fallback text style underlines text in yellow; the
      // reader must not inherit it.
      const fallback = TextStyle(
        color: Color(0xD0FF0000),
        fontFamily: 'monospace',
        fontSize: 48,
        fontWeight: FontWeight.w900,
        decoration: TextDecoration.underline,
        decorationColor: Color(0xFFFFFF00),
        decorationStyle: TextDecorationStyle.double,
      );
      await tester.pumpWidget(
        localeApp(
          home: const DefaultTextStyle(
            style: fallback,
            child: MaktabaReaderView(bookId: 'ara-bukhari'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final texts = find.byType(Text).evaluate().toList();
      expect(texts, isNotEmpty);
      for (final element in texts) {
        final text = element.widget as Text;
        final effective = DefaultTextStyle.of(element).style.merge(text.style);
        expect(
          effective.decoration,
          TextDecoration.none,
          reason: 'underline leaks into "${text.data}"',
        );
        expect(effective.decorationColor, isNot(const Color(0xFFFFFF00)));
      }
    });

    testWidgets('the font sheet previews the size before it is saved', (
      tester,
    ) async {
      await pumpReader(tester);
      await tester.tap(find.textContaining('حديث رقم 1').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.fontSize));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.maktabaFontPreview), findsOneWidget);
      final before = tester
          .widget<Text>(find.text(AppStrings.maktabaFontPreview))
          .style!
          .fontSize!;

      await tester.drag(find.byType(Slider), const Offset(120, 0));
      await tester.pumpAndSettle();

      final after = tester
          .widget<Text>(find.text(AppStrings.maktabaFontPreview))
          .style!
          .fontSize!;
      expect(after, greaterThan(before));
    });

    testWidgets('the end of the book offers the way back', (tester) async {
      await pumpReader(tester);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.maktabaEndOfBook), findsOneWidget);
      expect(find.text(AppStrings.maktabaBackToBooks), findsOneWidget);
    });

    testWidgets('an offline book shows the message and a retry', (
      tester,
    ) async {
      repository.failSection = true;
      await pumpReader(tester);

      expect(find.text(AppStrings.errorWidgetTitle), findsOneWidget);
      expect(find.text(AppStrings.tryAgain), findsOneWidget);

      repository.failSection = false;
      await tester.tap(find.text(AppStrings.tryAgain));
      await tester.pumpAndSettle();

      expect(find.textContaining('حديث رقم 1'), findsWidgets);
    });
  });
}
