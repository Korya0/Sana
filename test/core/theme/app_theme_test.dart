import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

void main() {
  group('AppTheme.light', () {
    final scheme = AppTheme.light.colorScheme;

    test('maps every slot to the light palette', () {
      expect(scheme.brightness, Brightness.light);
      expect(scheme.primary, AppColorsLight.primary);
      expect(scheme.onPrimary, AppColorsLight.textOnPrimary);
      expect(scheme.primaryContainer, AppColorsLight.surfaceBrand);
      expect(scheme.onPrimaryContainer, AppColorsLight.textOnPrimary);
      expect(scheme.secondary, AppColorsLight.secondary);
      expect(scheme.onSecondary, AppColorsLight.textOnSecondary);
      expect(scheme.secondaryContainer, AppColorsLight.surfaceBrandSecondary);
      expect(scheme.onSecondaryContainer, AppColorsLight.textOnSecondary);
      expect(scheme.tertiary, AppColorsLight.secondary);
      expect(scheme.onTertiary, AppColorsLight.textOnSecondary);
      expect(scheme.tertiaryContainer, AppColorsLight.surfaceBrandSecondary);
      expect(scheme.onTertiaryContainer, AppColorsLight.textOnSecondary);
      expect(scheme.error, AppColorsLight.errorText);
      expect(scheme.onError, AppColorsCommon.white);
      expect(scheme.errorContainer, AppColorsCommon.errorColor);
      expect(scheme.onErrorContainer, AppColorsCommon.white);
      expect(scheme.surface, AppColorsLight.secondaryScaffoldBackgroundColor);
      expect(scheme.onSurface, AppColorsLight.textPrimary);
      expect(scheme.onSurfaceVariant, AppColorsLight.textSecondary);
      expect(scheme.outline, AppColorsLight.dividerColor);
      expect(scheme.outlineVariant, AppColorsLight.dividerColor);
      expect(scheme.inverseSurface, AppColorsLight.textPrimary);
      expect(scheme.onInverseSurface, AppColorsLight.scaffoldBackgroundColor);
      expect(scheme.inversePrimary, AppColorsDark.primary);
      expect(scheme.surfaceTint, AppColorsLight.primary);
      expect(scheme.shadow, AppColorsCommon.black);
      expect(scheme.scrim, AppColorsCommon.black);
      expect(
        scheme.surfaceContainerLowest,
        AppColorsLight.secondaryScaffoldBackgroundColor,
      );
      expect(
        scheme.surfaceContainerLow,
        AppColorsLight.secondaryScaffoldBackgroundColor,
      );
      expect(scheme.surfaceContainer, AppColorsLight.scaffoldBackgroundColor);
      expect(scheme.surfaceContainerHigh, AppColorsLight.surfaceDisabled);
      expect(scheme.surfaceContainerHighest, AppColorsLight.dividerColor);
      expect(scheme.surfaceDim, AppColorsLight.surfaceDisabled);
      expect(
        scheme.surfaceBright,
        AppColorsLight.secondaryScaffoldBackgroundColor,
      );
    });

    test('uses the light tooltip text style', () {
      expect(
        AppTheme.light.tooltipTheme.textStyle,
        AppTextStyles.tooltipLight,
      );
    });

    test('exposes the light AppColors extension', () {
      expect(
        AppTheme.light.extension<AppColors>(),
        same(AppColors.light),
      );
    });
  });

  group('AppTheme.dark', () {
    final scheme = AppTheme.dark.colorScheme;

    test('maps every slot to the dark palette', () {
      expect(scheme.brightness, Brightness.dark);
      expect(scheme.primary, AppColorsDark.primary);
      expect(scheme.onPrimary, AppColorsDark.textOnPrimary);
      expect(scheme.primaryContainer, AppColorsDark.surfaceBrand);
      expect(scheme.onPrimaryContainer, AppColorsDark.textOnPrimary);
      expect(scheme.secondary, AppColorsDark.secondary);
      expect(scheme.onSecondary, AppColorsDark.textOnSecondary);
      expect(scheme.secondaryContainer, AppColorsDark.surfaceBrandSecondary);
      expect(scheme.onSecondaryContainer, AppColorsDark.textOnSecondary);
      expect(scheme.tertiary, AppColorsDark.secondary);
      expect(scheme.onTertiary, AppColorsDark.textOnSecondary);
      expect(scheme.tertiaryContainer, AppColorsDark.surfaceBrandSecondary);
      expect(scheme.onTertiaryContainer, AppColorsDark.textOnSecondary);
      expect(scheme.error, AppColorsDark.errorText);
      expect(scheme.onError, AppColorsCommon.white);
      expect(scheme.errorContainer, AppColorsCommon.errorColor);
      expect(scheme.onErrorContainer, AppColorsCommon.white);
      expect(scheme.surface, AppColorsDark.secondaryScaffoldBackgroundColor);
      expect(scheme.onSurface, AppColorsDark.textPrimary);
      expect(scheme.onSurfaceVariant, AppColorsDark.textSecondary);
      expect(scheme.outline, AppColorsDark.dividerColor);
      expect(scheme.outlineVariant, AppColorsDark.dividerColor);
      expect(scheme.inverseSurface, AppColorsDark.textPrimary);
      expect(scheme.onInverseSurface, AppColorsDark.scaffoldBackgroundColor);
      expect(scheme.inversePrimary, AppColorsLight.primary);
      expect(scheme.surfaceTint, AppColorsDark.primary);
      expect(scheme.shadow, AppColorsCommon.black);
      expect(scheme.scrim, AppColorsCommon.black);
      expect(
        scheme.surfaceContainerLowest,
        AppColorsDark.scaffoldBackgroundColor,
      );
      expect(
        scheme.surfaceContainerLow,
        AppColorsDark.secondaryScaffoldBackgroundColor,
      );
      expect(
        scheme.surfaceContainer,
        AppColorsDark.secondaryScaffoldBackgroundColor,
      );
      expect(scheme.surfaceContainerHigh, AppColorsDark.surfaceSelected);
      expect(scheme.surfaceContainerHighest, AppColorsDark.dividerColor);
      expect(scheme.surfaceDim, AppColorsDark.surfaceDisabled);
      expect(
        scheme.surfaceBright,
        AppColorsDark.secondaryScaffoldBackgroundColor,
      );
    });

    test('uses the dark tooltip text style', () {
      expect(AppTheme.dark.tooltipTheme.textStyle, AppTextStyles.tooltipDark);
    });

    test('exposes the dark AppColors extension', () {
      expect(AppTheme.dark.extension<AppColors>(), same(AppColors.dark));
    });
  });
}
