import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_primary_button.dart';
import 'package:sana/core/widgets/buttons/app_secondary_button.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppButton', () {
    testWidgets('renders the label and fires taps when primary', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppButton(label: AppStrings.save, onPressed: () => taps++),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('renders the label and fires taps when secondary', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppButton(
          label: AppStrings.save,
          variant: AppButtonVariant.secondary,
          onPressed: () => taps++,
        ),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('renders the label and fires taps when destructive', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppButton(
          label: AppStrings.delete,
          variant: AppButtonVariant.destructive,
          onPressed: () => taps++,
        ),
      );

      expect(find.text(AppStrings.delete), findsOneWidget);

      await tester.tap(find.text(AppStrings.delete));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not fire taps when disabled', (tester) async {
      await _pump(
        tester,
        child: const AppButton(label: AppStrings.save, onPressed: null),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        child: AppButton(label: AppStrings.save, onPressed: () {}),
      );
      await tester.pump();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
    });
  });

  group('AppPrimaryButton', () {
    testWidgets('renders the label and fires taps', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppPrimaryButton(
          label: AppStrings.save,
          onPressed: () => taps++,
        ),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not fire taps when disabled', (tester) async {
      await _pump(
        tester,
        child: const AppPrimaryButton(
          label: AppStrings.save,
          onPressed: null,
        ),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
    });
  });

  group('AppSecondaryButton', () {
    testWidgets('renders the label and fires taps', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppSecondaryButton(
          label: AppStrings.save,
          onPressed: () => taps++,
        ),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not fire taps when disabled', (tester) async {
      await _pump(
        tester,
        child: const AppSecondaryButton(
          label: AppStrings.save,
          onPressed: null,
        ),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
    });
  });
}

Future<void> _pump(WidgetTester tester, {required Widget child}) async {
  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
