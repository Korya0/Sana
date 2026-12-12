import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_action_toolbar.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppActionToolbar', () {
    testWidgets('separates horizontal items with dividers', (tester) async {
      await _pump(
        tester,
        AppActionToolbar(
          items: [
            _item(AppIcons.add),
            _item(AppIcons.delete),
          ],
        ),
      );

      expect(find.byIcon(AppIcons.add), findsOneWidget);
      expect(find.byIcon(AppIcons.delete), findsOneWidget);
      expect(find.byType(AppActionToolbarDivider), findsOneWidget);
    });

    testWidgets('stacks vertical items with dividers between them', (
      tester,
    ) async {
      await _pump(
        tester,
        AppActionToolbar(
          direction: Axis.vertical,
          items: [
            _item(AppIcons.add),
            _item(AppIcons.delete),
            _item(AppIcons.refresh),
          ],
        ),
      );

      expect(find.byType(AppActionToolbarDivider), findsNWidgets(2));

      final addY = tester.getTopLeft(find.byIcon(AppIcons.add)).dy;
      final deleteY = tester.getTopLeft(find.byIcon(AppIcons.delete)).dy;
      expect(deleteY, greaterThan(addY));
    });

    testWidgets('spreads items to the edges when spreading', (tester) async {
      await _pump(
        tester,
        SizedBox(
          width: 300,
          child: AppActionToolbar(
            shouldSpreadHorizontally: true,
            items: [
              _item(AppIcons.add),
              _item(AppIcons.delete),
            ],
          ),
        ),
      );

      final firstX = tester.getTopLeft(find.byIcon(AppIcons.add)).dx;
      final lastX = tester.getTopLeft(find.byIcon(AppIcons.delete)).dx;
      // RTL context: the first item sits at the right edge, the last at
      // the left, so compare the spread distance rather than direction.
      expect((lastX - firstX).abs(), greaterThan(100));
    });

    testWidgets('item taps reach their callbacks', (tester) async {
      var tapped = false;
      await _pump(
        tester,
        AppActionToolbar(
          items: [
            AppIconButton(
              icon: AppIcons.add,
              tooltip: AppStrings.addZikr,
              onPressed: () => tapped = true,
            ),
          ],
        ),
      );

      await tester.tap(find.byIcon(AppIcons.add));
      // The pressable holds activation for its minimum-visible window.
      await tester.pump(const Duration(milliseconds: 500));

      expect(tapped, isTrue);
    });
  });
}

AppIconButton _item(IconData icon) => AppIconButton(
  icon: icon,
  tooltip: 'action',
  onPressed: () {},
);

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, widget) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: widget!);
    },
    home: Scaffold(body: child),
  ),
);
