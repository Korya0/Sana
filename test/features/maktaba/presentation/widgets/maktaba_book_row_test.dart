import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_cover.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_book_row.dart';

import '../../../../helpers/locale_app_harness.dart';
import '../../helpers/maktaba_test_doubles.dart';

void main() {
  group('MaktabaBookRow', () {
    Future<void> pumpRow(
      WidgetTester tester, {
      required double? progress,
      VoidCallback? onPressed,
      VoidCallback? onCoverPressed,
    }) async {
      await tester.pumpWidget(
        localeApp(
          home: Scaffold(
            body: MaktabaBookRow(
              book: hadithBook(),
              progress: progress,
              onPressed: onPressed ?? () {},
              onCoverPressed: onCoverPressed ?? () {},
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('a started book shows «أكمل» alone and its progress bar', (
      tester,
    ) async {
      await pumpRow(tester, progress: 0.5);

      expect(find.text(AppStrings.maktabaContinue), findsOneWidget);
      expect(find.byType(MaktabaBookProgressBar), findsOneWidget);
      expect(
        find.byIcon(AppIcons.arrowForward),
        findsNothing,
        reason: 'a started book has no chevron',
      );
    });

    testWidgets('the progress bar sits under the title column in RTL', (
      tester,
    ) async {
      await pumpRow(tester, progress: 0.5);

      // The cover carries the title too; the title column is the last one.
      final title = tester.getRect(find.text('صحيح البخاري').last);
      final author = tester.getRect(find.text('البخاري · ت 256هـ'));
      final bar = tester.getRect(find.byType(MaktabaBookProgressBar));

      expect(bar.top, greaterThan(author.top));
      // The bar spans the whole title column; the title itself is only as wide
      // as its text, aligned to the column's right edge in RTL.
      expect(bar.right, moreOrLessEquals(title.right, epsilon: 1));
      expect(bar.left, lessThan(title.left));
      // Right to left: the filled part starts at the right edge.
      final fill = tester.widget<FractionallySizedBox>(
        find.descendant(
          of: find.byType(MaktabaBookProgressBar),
          matching: find.byType(FractionallySizedBox),
        ),
      );
      expect(fill.widthFactor, 0.5);
      expect(fill.alignment, AlignmentDirectional.centerStart);
    });

    testWidgets('an unstarted book shows the chevron alone', (tester) async {
      await pumpRow(tester, progress: null);

      expect(find.byIcon(AppIcons.arrowForward), findsOneWidget);
      expect(find.text(AppStrings.maktabaContinue), findsNothing);
      expect(find.byType(MaktabaBookProgressBar), findsNothing);
    });

    testWidgets('never shows a relative last-read time', (tester) async {
      await pumpRow(tester, progress: 0.2);

      for (final word in ['منذ', 'أمس', 'اليوم', 'الأسبوع الماضي', 'دقيقة']) {
        expect(
          find.textContaining(word),
          findsNothing,
          reason: 'no relative reading time is stored or shown',
        );
      }
    });

    testWidgets('the row opens the reader and the cover opens details', (
      tester,
    ) async {
      var opened = 0;
      var details = 0;
      await pumpRow(
        tester,
        progress: null,
        onPressed: () => opened++,
        onCoverPressed: () => details++,
      );

      await tester.tap(find.text('صحيح البخاري').last);
      // AppPressable fires after its minimum visible press window.
      await tester.pump(const Duration(milliseconds: 300));
      expect(opened, 1);
      expect(details, 0);

      await tester.tap(find.byType(MaktabaBookCover));
      await tester.pump(const Duration(milliseconds: 300));
      expect(details, 1);
    });
  });
}
