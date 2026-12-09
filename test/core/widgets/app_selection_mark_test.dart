import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_selection_mark.dart';

void main() {
  testWidgets('a chosen row shows the check in the on brand color', (
    tester,
  ) async {
    await _pump(tester, isSelected: true);

    final icon = tester.widget<Icon>(find.byType(Icon));
    final context = tester.element(find.byType(AppSelectionMark));

    expect(icon.icon, AppIcons.checkCircle);
    expect(icon.size, AppSize.icon20);
    expect(icon.color, context.color.textOnPrimary);
  });

  testWidgets('the tinted style draws a brand circle with a dark check', (
    tester,
  ) async {
    await _pump(tester, isSelected: true, style: AppSelectionMarkStyle.tinted);

    final disc = tester.widget<Container>(find.byType(Container));
    final decoration = disc.decoration! as BoxDecoration;
    final icon = tester.widget<Icon>(find.byType(Icon));
    final context = tester.element(find.byType(AppSelectionMark));

    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, context.color.primary);
    expect(icon.icon, AppIcons.check);
    expect(icon.size, AppSize.icon12);
    expect(icon.color, AppColorsCommon.black);
  });

  testWidgets('an unchosen row shows the empty circle', (tester) async {
    await _pump(tester, isSelected: false);

    expect(find.byType(Icon), findsNothing);

    final box = tester.widget<Container>(find.byType(Container));
    final decoration = box.decoration! as BoxDecoration;
    final context = tester.element(find.byType(AppSelectionMark));

    expect(decoration.shape, BoxShape.circle);
    expect(decoration.color, isNull);
    expect(
      (decoration.border! as Border).top.color,
      context.color.iconSecondary,
    );
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required bool isSelected,
  AppSelectionMarkStyle style = AppSelectionMarkStyle.glyph,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    builder: (context, child) {
      AppSize.init(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      );
    },
    home: Scaffold(
      body: Center(
        child: AppSelectionMark(isSelected: isSelected, style: style),
      ),
    ),
  ),
);
