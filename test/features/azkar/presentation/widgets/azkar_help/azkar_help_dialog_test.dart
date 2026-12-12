import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_dialog.dart';

import '../../../../../helpers/locale_app_harness.dart';

Future<void> _openDialog(
  WidgetTester tester, {
  ThemeData? theme,
  TextScaler textScaler = TextScaler.noScaling,
  bool disableAnimations = false,
  AzkarHelpScope scope = AzkarHelpScope.home,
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
              onPressed: () => AzkarHelpDialog.show(context, scope: scope),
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
  group('AzkarHelpDialog', () {
    testWidgets('renders title, first step, next and previous buttons', (
      tester,
    ) async {
      await _openDialog(tester);

      expect(find.text(AppStrings.azkarHelpTitle), findsOneWidget);
      expect(find.text(AppStrings.azkarHelpStepCreate), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);
      expect(find.text(AppStrings.helpGotIt), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'advances through all 6 home pages and goes back via Previous',
      (
        tester,
      ) async {
        await _openDialog(tester);

        // Page 1 -> Page 2
        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        expect(find.text(AppStrings.azkarHelpStepCounter), findsOneWidget);

        // Page 2 -> Page 1 via Previous
        await _tapAndSettleFrame(tester, find.text(AppStrings.previous));
        expect(find.text(AppStrings.azkarHelpStepCreate), findsOneWidget);

        // Advance to Page 6
        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        expect(
          find.text(AppStrings.azkarHelpStepHapticAndVolume),
          findsOneWidget,
        );

        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        expect(
          find.text(AppStrings.azkarHelpStepOpenCustomAzkar),
          findsOneWidget,
        );

        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        expect(
          find.text(AppStrings.azkarHelpStepCustomAzkarForm),
          findsOneWidget,
        );

        await _tapAndSettleFrame(tester, find.text(AppStrings.next));
        expect(
          find.text(AppStrings.azkarHelpStepCustomAzkarReorder),
          findsOneWidget,
        );
        expect(find.text(AppStrings.helpGotIt), findsOneWidget);

        // Close on Got It
        await _tapAndSettleFrame(tester, find.text(AppStrings.helpGotIt));
        expect(find.byType(AzkarHelpDialog), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('azkarReading scope omits Tasbeeh create page', (tester) async {
      await _openDialog(tester, scope: AzkarHelpScope.azkarReading);

      expect(find.text(AppStrings.azkarHelpStepCreate), findsNothing);
      expect(find.text(AppStrings.azkarHelpStepCounter), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('customAzkarForm scope shows only form and reorder pages', (
      tester,
    ) async {
      await _openDialog(tester, scope: AzkarHelpScope.customAzkarForm);

      expect(
        find.text(AppStrings.azkarHelpStepCustomAzkarForm),
        findsOneWidget,
      );
      await _tapAndSettleFrame(tester, find.text(AppStrings.next));
      expect(
        find.text(AppStrings.azkarHelpStepCustomAzkarReorder),
        findsOneWidget,
      );
      expect(find.text(AppStrings.helpGotIt), findsOneWidget);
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
      expect(find.text(AppStrings.azkarHelpStepCounter), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(AppStrings.azkarHelpStepCreate), findsOneWidget);
    });

    testWidgets('close button dismisses the dialog', (tester) async {
      await _openDialog(tester);

      await _tapAndSettleFrame(tester, find.byIcon(AppIcons.close));
      expect(find.byType(AzkarHelpDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders cleanly across all pages in dark theme at 1.5x text scale',
      (
        tester,
      ) async {
        await _openDialog(
          tester,
          theme: AppTheme.dark,
          textScaler: const TextScaler.linear(1.5),
          disableAnimations: true,
        );

        expect(find.text(AppStrings.azkarHelpStepCreate), findsOneWidget);
        for (final step in const [
          AppStrings.azkarHelpStepCounter,
          AppStrings.azkarHelpStepHapticAndVolume,
          AppStrings.azkarHelpStepOpenCustomAzkar,
          AppStrings.azkarHelpStepCustomAzkarForm,
          AppStrings.azkarHelpStepCustomAzkarReorder,
        ]) {
          await _tapAndSettleFrame(tester, find.text(AppStrings.next));
          expect(find.text(step), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  });
}
