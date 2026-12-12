import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    colors: AppColors.light,
    readerColors: MaktabaReaderColors.light,
    inversePrimary: AppColorsDark.primary,
    surfaceContainerLowest: AppColorsLight.secondaryScaffoldBackgroundColor,
    surfaceContainer: AppColorsLight.scaffoldBackgroundColor,
    surfaceContainerHigh: AppColorsLight.surfaceDisabled,
    tooltipTextStyle: AppTextStyles.tooltipLight,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    colors: AppColors.dark,
    readerColors: MaktabaReaderColors.dark,
    inversePrimary: AppColorsLight.primary,
    surfaceContainerLowest: AppColorsDark.scaffoldBackgroundColor,
    surfaceContainer: AppColorsDark.secondaryScaffoldBackgroundColor,
    surfaceContainerHigh: AppColorsDark.surfaceSelected,
    tooltipTextStyle: AppTextStyles.tooltipDark,
  );

  // The two schemes differ only in the palette-derived values passed in
  // explicitly: the crossed inversePrimary and the surface container sources.
  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColors colors,
    required MaktabaReaderColors readerColors,
    required Color inversePrimary,
    required Color surfaceContainerLowest,
    required Color surfaceContainer,
    required Color surfaceContainerHigh,
    required TextStyle tooltipTextStyle,
  }) => ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: AppFontsFamily.cairo,
    scaffoldBackgroundColor: colors.scaffoldBackgroundColor,
    dividerColor: colors.dividerColor,
    splashFactory: NoSplash.splashFactory,
    splashColor: AppColorsCommon.transparent,
    highlightColor: AppColorsCommon.transparent,
    hoverColor: AppColorsCommon.transparent,
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(AppSize.tooltipRadius),
      ),
      textStyle: tooltipTextStyle,
    ),
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.textOnPrimary,
      primaryContainer: colors.surfaceBrand,
      onPrimaryContainer: colors.textOnPrimary,
      secondary: colors.secondary,
      onSecondary: colors.textOnSecondary,
      secondaryContainer: colors.surfaceBrandSecondary,
      onSecondaryContainer: colors.textOnSecondary,
      tertiary: colors.secondary,
      onTertiary: colors.textOnSecondary,
      tertiaryContainer: colors.surfaceBrandSecondary,
      onTertiaryContainer: colors.textOnSecondary,
      error: colors.errorText,
      onError: AppColorsCommon.white,
      errorContainer: AppColorsCommon.errorColor,
      onErrorContainer: AppColorsCommon.white,
      surface: colors.secondaryScaffoldBackgroundColor,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.dividerColor,
      outlineVariant: colors.dividerColor,
      inverseSurface: colors.textPrimary,
      onInverseSurface: colors.scaffoldBackgroundColor,
      inversePrimary: inversePrimary,
      surfaceTint: colors.primary,
      shadow: AppColorsCommon.black,
      scrim: AppColorsCommon.black,
      surfaceContainerLowest: surfaceContainerLowest,
      surfaceContainerLow: colors.secondaryScaffoldBackgroundColor,
      surfaceContainer: surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh,
      surfaceContainerHighest: colors.dividerColor,
      surfaceDim: colors.surfaceDisabled,
      surfaceBright: colors.secondaryScaffoldBackgroundColor,
    ),
    extensions: [colors, readerColors],
  );
}
