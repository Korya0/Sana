import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/custom_app_divider.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('CustomAppDivider', () {
    testWidgets('draws three sparkles with a larger centre one', (
      tester,
    ) async {
      await _pump(tester, const CustomAppDivider());

      final sparkles = find.byIcon(AppIcons.sparkle);
      expect(sparkles, findsNWidgets(3));

      final sizes = tester
          .widgetList<Icon>(sparkles)
          .map((icon) => icon.size)
          .toList();
      expect(sizes[0], AppSize.icon8);
      expect(sizes[1], AppSize.icon12);
      expect(sizes[2], AppSize.icon8);
    });

    testWidgets('spans the available width', (tester) async {
      await _pump(tester, const CustomAppDivider());

      final size = tester.getSize(find.byType(CustomAppDivider));
      expect(size.width, closeTo(400, 0.01));
    });
  });
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, widget) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: widget!);
    },
    home: Scaffold(body: SizedBox(width: 400, child: child)),
  ),
);
