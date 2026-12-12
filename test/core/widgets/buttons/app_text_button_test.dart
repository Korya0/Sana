import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppTextButton', () {
    testWidgets('renders the label and fires taps when enabled', (
      tester,
    ) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppTextButton(label: AppStrings.save, onPressed: () => taps++),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not fire taps when disabled', (tester) async {
      await _pump(
        tester,
        child: const AppTextButton(label: AppStrings.save, onPressed: null),
      );

      expect(find.text(AppStrings.save), findsOneWidget);

      await tester.tap(find.text(AppStrings.save));
      await tester.pumpAndSettle();
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        child: AppTextButton(label: AppStrings.save, onPressed: () {}),
      );
      await tester.pump();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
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
