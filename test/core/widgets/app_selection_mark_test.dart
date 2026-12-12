import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_selection_mark.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppSelectionMark', () {
    testWidgets('a chosen row shows the filled circle with a check', (
      tester,
    ) async {
      await _pump(tester, isSelected: true);

      expect(find.byIcon(AppIcons.check), findsOneWidget);
      expect(
        tester.getSize(find.byIcon(AppIcons.check)).width,
        closeTo(AppSize.icon12, 0.01),
      );

      final size = tester.getSize(find.byType(AppSelectionMark));
      expect(size.width, closeTo(AppSize.icon20, 0.01));
      expect(size.height, closeTo(AppSize.icon20, 0.01));
    });

    testWidgets('an unchosen row shows no check icon', (tester) async {
      await _pump(tester, isSelected: false);

      expect(find.byIcon(AppIcons.check), findsNothing);

      final size = tester.getSize(find.byType(AppSelectionMark));
      expect(size.width, closeTo(AppSize.icon20, 0.01));
      expect(size.height, closeTo(AppSize.icon20, 0.01));
    });
  });
}

Future<void> _pump(WidgetTester tester, {required bool isSelected}) =>
    tester.pumpWidget(
      localeApp(
        theme: AppTheme.light,
        builder: (context, child) {
          AppSize.init(context);
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
        home: Scaffold(
          body: Center(child: AppSelectionMark(isSelected: isSelected)),
        ),
      ),
    );
