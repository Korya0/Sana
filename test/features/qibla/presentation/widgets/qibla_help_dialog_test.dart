import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/qibla/presentation/widgets/qibla_help_dialog.dart';

import 'widget_test_harness.dart';

Future<void> _openDialog(
  WidgetTester tester, {
  Size size = const Size(400, 900),
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  await pumpQiblaWidget(
    tester,
    Builder(
      builder: (context) => ElevatedButton(
        onPressed: () => QiblaHelpDialog.show(context),
        child: const Text('open'),
      ),
    ),
    size: size,
    textScaler: textScaler,
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  group('QiblaHelpDialog', () {
    testWidgets('renders title, first step, next and previous buttons', (
      tester,
    ) async {
      await _openDialog(tester);

      expect(find.text(AppStrings.qiblaHelpTitle), findsOneWidget);
      expect(find.text(AppStrings.qiblaHelpStepFlat), findsOneWidget);
      expect(find.text(AppStrings.next), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);
      expect(find.text(AppStrings.helpGotIt), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('advances and goes back via buttons and closes on got it', (
      tester,
    ) async {
      await _openDialog(tester);

      // Tapping Previous on page 1 is a no-op.
      await tester.tap(find.text(AppStrings.previous));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepFlat), findsOneWidget);

      // Page 1 -> Page 2 -> Page 3
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepRotate), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepFacing), findsOneWidget);
      expect(find.text(AppStrings.helpGotIt), findsOneWidget);
      expect(find.text(AppStrings.previous), findsOneWidget);

      // Page 3 -> Page 2 via Previous
      await tester.tap(find.text(AppStrings.previous));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepRotate), findsOneWidget);

      // Back to Page 3 and close on Got It
      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.helpGotIt));
      await tester.pumpAndSettle();
      expect(find.byType(QiblaHelpDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('supports horizontal swipe forward and backward', (
      tester,
    ) async {
      await _openDialog(tester);

      await tester.drag(find.byType(PageView), const Offset(300, 0));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepRotate), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.qiblaHelpStepFlat), findsOneWidget);
    });

    testWidgets('close button dismisses the dialog', (tester) async {
      await _openDialog(tester);

      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
      expect(find.byType(QiblaHelpDialog), findsNothing);
    });

    testWidgets('fits small screen with 1.5x text scale', (tester) async {
      await _openDialog(
        tester,
        size: const Size(320, 640),
        textScaler: const TextScaler.linear(1.5),
      );

      expect(find.byType(QiblaHelpDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
