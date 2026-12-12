import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_label_button.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppIconLabelButton', () {
    testWidgets('renders the icon and label and fires taps', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        child: AppIconLabelButton(
          icon: AppIcons.refresh,
          label: AppStrings.resetCounter,
          onPressed: () => taps++,
        ),
      );

      expect(find.byIcon(AppIcons.refresh), findsOneWidget);
      expect(find.text(AppStrings.resetCounter), findsOneWidget);
      expect(
        tester.getSize(find.byType(AppIconLabelButton)).height,
        AppSize.h64,
      );
      expect(
        tester.getSize(find.byType(AppIconLabelButton)).width,
        greaterThanOrEqualTo(AppSize.w88),
      );

      final handle = tester.ensureSemantics();
      final node = tester.getSemantics(find.byType(AppIconLabelButton));
      expect(node.flagsCollection.isEnabled, Tristate.isTrue);
      handle.dispose();

      await tester.tap(find.text(AppStrings.resetCounter));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('reports disabled when onPressed is null', (tester) async {
      await _pump(
        tester,
        child: const AppIconLabelButton(
          icon: AppIcons.refresh,
          label: AppStrings.resetCounter,
          onPressed: null,
        ),
      );

      expect(find.byIcon(AppIcons.refresh), findsOneWidget);
      expect(find.text(AppStrings.resetCounter), findsOneWidget);

      final handle = tester.ensureSemantics();
      final node = tester.getSemantics(find.byType(AppIconLabelButton));
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();

      await tester.tap(find.byType(AppIconLabelButton));
      await tester.pump();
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
