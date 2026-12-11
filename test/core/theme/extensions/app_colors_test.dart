import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';

void main() {
  group('AppColors', () {
    test('light and dark palettes carry their palette values', () {
      expect(AppColors.light.primary, AppColorsLight.primary);
      expect(
        AppColors.light.scaffoldBackgroundColor,
        AppColorsLight.scaffoldBackgroundColor,
      );
      expect(AppColors.dark.primary, AppColorsDark.primary);
      expect(
        AppColors.dark.scaffoldBackgroundColor,
        AppColorsDark.scaffoldBackgroundColor,
      );
    });

    test('copyWith overrides one field and keeps the rest', () {
      final copied =
          AppColors.light.copyWith(primary: AppColorsDark.primary) as AppColors;

      expect(copied.primary, AppColorsDark.primary);
      expect(copied.secondary, AppColors.light.secondary);
      expect(copied.textPrimary, AppColors.light.textPrimary);
      expect(copied.dividerColor, AppColors.light.dividerColor);
    });

    test('copyWith without arguments keeps every value', () {
      final copied = AppColors.dark.copyWith() as AppColors;

      expect(copied.primary, AppColors.dark.primary);
      expect(copied.errorText, AppColors.dark.errorText);
      expect(copied.trackColor, AppColors.dark.trackColor);
    });

    test('lerp returns the light palette at 0 and dark at 1', () {
      final atStart = AppColors.light.lerp(AppColors.dark, 0) as AppColors;
      final atEnd = AppColors.light.lerp(AppColors.dark, 1) as AppColors;

      expect(atStart.primary, AppColors.light.primary);
      expect(atStart.textPrimary, AppColors.light.textPrimary);
      expect(atEnd.primary, AppColors.dark.primary);
      expect(atEnd.textPrimary, AppColors.dark.textPrimary);
    });

    test('lerp blends midpoints between differing colors', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5) as AppColors;

      expect(
        mid.primary,
        Color.lerp(AppColorsLight.primary, AppColorsDark.primary, 0.5),
      );
      expect(mid.primary, isNot(AppColors.light.primary));
      expect(mid.primary, isNot(AppColors.dark.primary));
    });

    test('lerp with no other palette returns this instance', () {
      expect(AppColors.light.lerp(null, 0.5), same(AppColors.light));
    });
  });
}
