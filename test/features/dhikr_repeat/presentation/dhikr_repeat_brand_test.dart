import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/dhikr_repeat/presentation/widgets/home/dhikr_repeat_home_card.dart';

// Reads the colors the feature renders under, from the widget itself
Future<AppColors> _cardColors(WidgetTester tester, ThemeData theme) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const Scaffold(body: DhikrRepeatHomeCard()),
    ),
  );

  final element = tester.element(find.byType(DhikrRepeatHomeCard));
  return Theme.of(element).extension<AppColors>()!;
}

void main() {
  testWidgets('light mode keeps the app green instead of the board gold', (
    tester,
  ) async {
    final colors = await _cardColors(tester, AppTheme.light);

    expect(colors.primary, AppColorsLight.primary);
    expect(colors.textBrand, AppColorsLight.textBrand);
    expect(colors.iconPrimary, AppColorsLight.iconPrimary);
    expect(colors.surfaceBrand, AppColorsLight.surfaceBrand);
    // The board gold the screen used to carry in light mode
    expect(colors.primary, isNot(AppColorsDark.primary));

    // The entry icon reads the same token, so it turns green with the rest
    final icon = tester.widget<Icon>(find.byIcon(AppIcons.mosque));
    expect(icon.color, AppColorsLight.iconPrimary);
  });

  testWidgets('dark mode keeps the app gold', (tester) async {
    final colors = await _cardColors(tester, AppTheme.dark);

    expect(colors.primary, AppColorsDark.primary);
    expect(colors.textBrand, AppColorsDark.textBrand);
    expect(colors.iconPrimary, AppColorsDark.iconPrimary);

    final icon = tester.widget<Icon>(find.byIcon(AppIcons.mosque));
    expect(icon.color, AppColorsDark.iconPrimary);
  });
}
