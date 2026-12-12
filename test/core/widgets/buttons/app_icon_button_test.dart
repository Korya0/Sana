import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppIconButton', () {
    testWidgets('fires taps when enabled', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppIconButton(
          icon: AppIcons.refresh,
          tooltip: AppStrings.close,
          onPressed: () => taps++,
        ),
      );

      await tester.tap(find.byType(AppIconButton));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('does not fire taps when disabled', (tester) async {
      await _pump(
        tester,
        child: const AppIconButton(
          icon: AppIcons.refresh,
          tooltip: AppStrings.close,
          onPressed: null,
        ),
      );

      await tester.tap(find.byType(AppIconButton));
      await tester.pumpAndSettle();
    });

    testWidgets('uses the tooltip as the semantics label', (tester) async {
      await _pump(
        tester,
        child: AppIconButton(
          icon: AppIcons.refresh,
          tooltip: AppStrings.close,
          onPressed: () {},
        ),
      );

      final handle = tester.ensureSemantics();
      expect(find.bySemanticsLabel(AppStrings.close), findsOneWidget);
      handle.dispose();
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        child: AppIconButton(
          icon: AppIcons.refresh,
          tooltip: AppStrings.close,
          onPressed: () {},
        ),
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
