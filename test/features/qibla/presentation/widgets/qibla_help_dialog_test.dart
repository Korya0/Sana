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
  testWidgets('renders title, first step, next and skip buttons', (
    tester,
  ) async {
    await _openDialog(tester);

    expect(find.text(AppStrings.qiblaHelpTitle), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpStepFlat), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpNext), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpSkip), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpGotIt), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('advances through all 3 pages and closes on got it', (
    tester,
  ) async {
    await _openDialog(tester);

    // Page 1 -> Page 2
    await tester.tap(find.text(AppStrings.qiblaHelpNext));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.qiblaHelpStepRotate), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpNext), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpSkip), findsOneWidget);

    // Page 2 -> Page 3
    await tester.tap(find.text(AppStrings.qiblaHelpNext));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.qiblaHelpStepFacing), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpGotIt), findsOneWidget);
    expect(find.text(AppStrings.qiblaHelpSkip), findsNothing);

    // Close on Got It
    await tester.tap(find.text(AppStrings.qiblaHelpGotIt));
    await tester.pumpAndSettle();
    expect(find.byType(QiblaHelpDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('skip and close buttons dismiss the dialog', (tester) async {
    await _openDialog(tester);

    await tester.tap(find.text(AppStrings.qiblaHelpSkip));
    await tester.pumpAndSettle();
    expect(find.byType(QiblaHelpDialog), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(QiblaHelpDialog), findsOneWidget);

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
}
