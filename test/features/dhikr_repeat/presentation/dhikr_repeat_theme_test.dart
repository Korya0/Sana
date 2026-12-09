import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/features/dhikr_repeat/presentation/theme/dhikr_repeat_palette.dart';
import 'package:sana/features/dhikr_repeat/presentation/theme/dhikr_repeat_theme.dart';

// Relative luminance of a channel, WCAG 2.1
double _channel(double value) => value <= 0.03928
    ? value / 12.92
    : math.pow((value + 0.055) / 1.055, 2.4).toDouble();

double _luminance(Color color) =>
    0.2126 * _channel(color.r) +
    0.7152 * _channel(color.g) +
    0.0722 * _channel(color.b);

// Contrast ratio between two opaque colors
double _contrast(Color foreground, Color background) {
  final first = _luminance(foreground);
  final second = _luminance(background);
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

// Reads the feature's colors under an app theme
Future<AppColors> _colorsUnder(
  WidgetTester tester,
  ThemeData theme,
) async {
  late AppColors colors;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) {
          colors = DhikrRepeatTheme.of(context).extension<AppColors>()!;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return colors;
}

void main() {
  const card = Color(0xFFFFFFFF);
  const scaffold = Color(0xFFF5F6F8);

  test('the light tokens stay above the contrast floors', () {
    // Text on a light card needs 4.5:1
    expect(
      _contrast(DhikrRepeatPalette.goldText, card),
      greaterThanOrEqualTo(4.5),
    );
    expect(
      _contrast(DhikrRepeatPalette.goldText, scaffold),
      greaterThanOrEqualTo(4.5),
    );

    // Rings, hairlines and icons are UI components: 3:1
    expect(
      _contrast(DhikrRepeatPalette.goldUi, card),
      greaterThanOrEqualTo(3),
    );
    expect(
      _contrast(DhikrRepeatPalette.goldUi, scaffold),
      greaterThanOrEqualTo(3),
    );

    // Text and icons on the gold fill
    expect(
      _contrast(DhikrRepeatPalette.onGold, DhikrRepeatPalette.gold),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('the light theme carries the board gold through the tokens', (
    tester,
  ) async {
    final colors = await _colorsUnder(tester, AppTheme.light);

    expect(colors.primary, DhikrRepeatPalette.goldUi);
    expect(colors.borderBrand, DhikrRepeatPalette.goldUi);
    expect(colors.iconPrimary, DhikrRepeatPalette.goldUi);
    expect(colors.surfaceBrand, DhikrRepeatPalette.gold);
    expect(colors.textBrand, DhikrRepeatPalette.goldText);
    expect(colors.textOnPrimary, DhikrRepeatPalette.onGold);
    // Untouched tokens keep the app's light palette
    expect(
      colors.secondaryScaffoldBackgroundColor,
      AppColorsLight.secondaryScaffoldBackgroundColor,
    );
  });

  testWidgets('the dark theme keeps the app gold', (tester) async {
    final colors = await _colorsUnder(tester, AppTheme.dark);
    final app = AppTheme.dark.extension<AppColors>()!;

    expect(colors.primary, app.primary);
    expect(colors.surfaceBrand, app.surfaceBrand);
    expect(colors.textBrand, app.textBrand);
  });
}
