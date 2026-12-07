import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppFontsFamily.cairo,
    scaffoldBackgroundColor: AppColorsLight.scaffoldBackgroundColor,
    dividerColor: AppColorsLight.dividerColor,
    splashFactory: NoSplash.splashFactory,
    splashColor: AppColorsCommon.transparent,
    highlightColor: AppColorsCommon.transparent,
    hoverColor: AppColorsCommon.transparent,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColorsLight.primary,
        borderRadius: BorderRadius.circular(AppSize.tooltipRadius),
      ),
      textStyle: const TextStyle(color: AppColorsLight.textOnPrimary),
    ),
    colorScheme: const ColorScheme.light(
      primary: AppColorsLight.primary,
      onPrimary: AppColorsLight.textOnPrimary,
      primaryContainer: AppColorsLight.surfaceBrand,
      onPrimaryContainer: AppColorsLight.textOnPrimary,
      secondary: AppColorsLight.secondary,
      onSecondary: AppColorsLight.textOnSecondary,
      secondaryContainer: AppColorsLight.surfaceBrandSecondary,
      onSecondaryContainer: AppColorsLight.textOnSecondary,
      tertiary: AppColorsLight.secondary,
      onTertiary: AppColorsLight.textOnSecondary,
      tertiaryContainer: AppColorsLight.surfaceBrandSecondary,
      onTertiaryContainer: AppColorsLight.textOnSecondary,
      error: AppColorsLight.errorText,
      onError: AppColorsCommon.white,
      errorContainer: AppColorsCommon.errorColor,
      onErrorContainer: AppColorsCommon.white,
      surface: AppColorsLight.secondaryScaffoldBackgroundColor,
      onSurface: AppColorsLight.textPrimary,
      onSurfaceVariant: AppColorsLight.textSecondary,
      outline: AppColorsLight.dividerColor,
      outlineVariant: AppColorsLight.dividerColor,
      inverseSurface: AppColorsLight.textPrimary,
      onInverseSurface: AppColorsLight.scaffoldBackgroundColor,
      inversePrimary: AppColorsDark.primary,
      surfaceTint: AppColorsLight.primary,
      shadow: AppColorsCommon.black,
      scrim: AppColorsCommon.black,
      surfaceContainerLowest: AppColorsLight.secondaryScaffoldBackgroundColor,
      surfaceContainerLow: AppColorsLight.secondaryScaffoldBackgroundColor,
      surfaceContainer: AppColorsLight.scaffoldBackgroundColor,
      surfaceContainerHigh: AppColorsLight.surfaceDisabled,
      surfaceContainerHighest: AppColorsLight.dividerColor,
    ),
    extensions: const [
      AppColors.light,
    ],
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: AppFontsFamily.cairo,
    scaffoldBackgroundColor: AppColorsDark.scaffoldBackgroundColor,
    dividerColor: AppColorsDark.dividerColor,
    splashFactory: NoSplash.splashFactory,
    splashColor: AppColorsCommon.transparent,
    highlightColor: AppColorsCommon.transparent,
    hoverColor: AppColorsCommon.transparent,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColorsDark.primary,
        borderRadius: BorderRadius.circular(AppSize.tooltipRadius),
      ),
      textStyle: const TextStyle(color: AppColorsDark.textOnPrimary),
    ),
    colorScheme: const ColorScheme.dark(
      primary: AppColorsDark.primary,
      onPrimary: AppColorsDark.textOnPrimary,
      primaryContainer: AppColorsDark.surfaceBrand,
      onPrimaryContainer: AppColorsDark.textOnPrimary,
      secondary: AppColorsDark.secondary,
      onSecondary: AppColorsDark.textOnSecondary,
      secondaryContainer: AppColorsDark.surfaceBrandSecondary,
      onSecondaryContainer: AppColorsDark.textOnSecondary,
      tertiary: AppColorsDark.secondary,
      onTertiary: AppColorsDark.textOnSecondary,
      tertiaryContainer: AppColorsDark.surfaceBrandSecondary,
      onTertiaryContainer: AppColorsDark.textOnSecondary,
      error: AppColorsDark.errorText,
      onError: AppColorsCommon.white,
      errorContainer: AppColorsCommon.errorColor,
      onErrorContainer: AppColorsCommon.white,
      surface: AppColorsDark.secondaryScaffoldBackgroundColor,
      onSurface: AppColorsDark.textPrimary,
      onSurfaceVariant: AppColorsDark.textSecondary,
      outline: AppColorsDark.dividerColor,
      outlineVariant: AppColorsDark.dividerColor,
      inverseSurface: AppColorsDark.textPrimary,
      onInverseSurface: AppColorsDark.scaffoldBackgroundColor,
      inversePrimary: AppColorsLight.primary,
      surfaceTint: AppColorsDark.primary,
      shadow: AppColorsCommon.black,
      scrim: AppColorsCommon.black,
      surfaceContainerLowest: AppColorsDark.scaffoldBackgroundColor,
      surfaceContainerLow: AppColorsDark.secondaryScaffoldBackgroundColor,
      surfaceContainer: AppColorsDark.secondaryScaffoldBackgroundColor,
      surfaceContainerHigh: AppColorsDark.surfaceSelected,
      surfaceContainerHighest: AppColorsDark.dividerColor,
    ),
    extensions: const [
      AppColors.dark,
    ],
  );
}
