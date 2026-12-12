import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/quran/presentation/widgets/quran_help/quran_help_dialog.dart';

import '../../../../../helpers/locale_app_harness.dart';

Future<void> _openDialog(
  WidgetTester tester, {
  ThemeData? theme,
  TextScaler textScaler = TextScaler.noScaling,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    localeApp(
      theme: theme ?? AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScaler,
            disableAnimations: disableAnimations,
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => QuranHelpDialog.show(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _tapAndSettleFrame(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump();
}

void main() {
  group('QuranHelpDialog', () {
    testWidgets('renders title, first step, next and previous buttons', (
      tester,
    ) async {
      await _openDialog(tester);

      expect(find.text(AppStrings.quranHelpTitle), findsOneWidget);
      expect(find.text(AppStrings.quranHelpStepLongPress), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);
      expect(find.text(AppStrings.helpGotIt), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('advances and goes back via buttons and closes on got it', (
      tester,
    ) async {
      await _openDialog(tester);

      // Page 1 -> Page 2
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      expect(find.text(AppStrings.quranHelpStepTasmee), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);

      // Page 2 -> Page 1 via Previous
      await _tapAndSettleFrame(tester, find.text(AppStrings.previous));
      expect(find.text(AppStrings.quranHelpStepLongPress), findsOneWidget);

      // Page 1 -> Page 2 -> Page 3
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      expect(find.text(AppStrings.quranHelpStepAutoScroll), findsOneWidget);
      expect(find.text(AppStrings.helpGotIt), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);

      // Close on Got It
      await _tapAndSettleFrame(tester, find.text(AppStrings.helpGotIt));
      expect(find.byType(QuranHelpDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports horizontal swipe forward and backward', (
      tester,
    ) async {
      await _openDialog(tester);

      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(AppStrings.quranHelpStepTasmee), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(AppStrings.quranHelpStepLongPress), findsOneWidget);
    });

    testWidgets('close button dismisses the dialog', (tester) async {
      await _openDialog(tester);

      await _tapAndSettleFrame(tester, find.byIcon(AppIcons.close));
      expect(find.byType(QuranHelpDialog), findsNothing);

      await _tapAndSettleFrame(tester, find.text('open'));
      expect(find.byType(QuranHelpDialog), findsOneWidget);

      await _tapAndSettleFrame(tester, find.byTooltip(AppStrings.close));
      expect(find.byType(QuranHelpDialog), findsNothing);
    });

    testWidgets('works with reduced motion, dark theme, and 1.5x text scale', (
      tester,
    ) async {
      await _openDialog(
        tester,
        theme: AppTheme.dark,
        textScaler: const TextScaler.linear(1.5),
        disableAnimations: true,
      );

      expect(find.text(AppStrings.quranHelpStepLongPress), findsOneWidget);
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      expect(find.text(AppStrings.quranHelpStepTasmee), findsOneWidget);
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      expect(find.text(AppStrings.quranHelpStepAutoScroll), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('meets tap-target and label accessibility guidelines', (
      tester,
    ) async {
      await _openDialog(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });
}
