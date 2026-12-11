import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';

void main() {
  group('AppConstants', () {
    test('theme strings match the ThemeMode storage names', () {
      // ThemeCubit persists these strings; a rename here would silently
      // reset every user's saved theme to system.
      expect(AppConstants.themeLight, ThemeMode.light.name);
      expect(AppConstants.themeDark, ThemeMode.dark.name);
      expect(AppConstants.themeSystem, ThemeMode.system.name);
    });

    test('the tap-target floor stays at the 48dp accessibility minimum', () {
      expect(AppConstants.minTapTarget, 48);
    });

    test('opacity tokens stay inside the 0..1 range', () {
      const opacities = [
        AppConstants.opacityTransparent,
        AppConstants.opacityGhost,
        AppConstants.opacitySubtle,
        AppConstants.opacityFaint,
        AppConstants.opacityMuted,
        AppConstants.opacityFull,
        AppConstants.opacityPressed,
        AppConstants.opacityDisabled,
      ];

      for (final opacity in opacities) {
        expect(opacity, inInclusiveRange(0, 1));
      }
      expect(AppConstants.opacityTransparent, 0);
      expect(AppConstants.opacityFull, 1);
    });

    test('progress endpoints are exactly 0 and 1', () {
      expect(AppConstants.progressStart, 0);
      expect(AppConstants.progressComplete, 1);
    });

    test('line heights are positive', () {
      const heights = [
        AppConstants.lineHeightCompact,
        AppConstants.lineHeightQuran,
        AppConstants.lineHeightZikr,
        AppConstants.lineHeightDialog,
        AppConstants.lineHeightLabel,
      ];

      for (final height in heights) {
        expect(height, greaterThan(0));
      }
    });
  });
}
