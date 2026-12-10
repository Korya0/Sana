import 'package:flutter/material.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.scaffoldBackgroundColor,
    required this.secondaryScaffoldBackgroundColor,
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.errorText,
    required this.iconNeutral,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.iconDisabled,
    required this.textBrand,
    required this.iconBrand,
    required this.surfaceBrand,
    required this.surfaceBrandSecondary,
    required this.surfaceSelected,
    required this.surfaceDisabled,
    required this.borderBrand,
    required this.dividerColor,
    required this.trackColor,
    required this.actionPrimary,
    required this.textOnPrimary,
    required this.iconOnPrimary,
    required this.textOnSecondary,
  });

  // Backgrounds
  final Color scaffoldBackgroundColor;
  final Color secondaryScaffoldBackgroundColor;

  // Brand
  final Color primary;
  final Color secondary;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textDisabled;
  final Color errorText;
  final Color textBrand;

  // Icons
  final Color iconNeutral;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color iconDisabled;
  final Color iconBrand;

  // Surfaces
  final Color surfaceBrand;
  final Color surfaceBrandSecondary;
  final Color surfaceSelected;
  final Color surfaceDisabled;

  // Borders
  final Color borderBrand;
  final Color dividerColor;
  final Color trackColor;

  // Actions
  final Color actionPrimary;
  final Color textOnPrimary;
  final Color iconOnPrimary;
  final Color textOnSecondary;

  @override
  ThemeExtension<AppColors> copyWith({
    Color? scaffoldBackgroundColor,
    Color? secondaryScaffoldBackgroundColor,
    Color? primary,
    Color? secondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? errorText,
    Color? iconNeutral,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? iconDisabled,
    Color? textBrand,
    Color? iconBrand,
    Color? surfaceBrand,
    Color? surfaceBrandSecondary,
    Color? surfaceSelected,
    Color? surfaceDisabled,
    Color? borderBrand,
    Color? dividerColor,
    Color? trackColor,
    Color? actionPrimary,
    Color? textOnPrimary,
    Color? iconOnPrimary,
    Color? textOnSecondary,
  }) => AppColors(
    scaffoldBackgroundColor:
        scaffoldBackgroundColor ?? this.scaffoldBackgroundColor,
    secondaryScaffoldBackgroundColor:
        secondaryScaffoldBackgroundColor ??
        this.secondaryScaffoldBackgroundColor,
    primary: primary ?? this.primary,
    secondary: secondary ?? this.secondary,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textDisabled: textDisabled ?? this.textDisabled,
    errorText: errorText ?? this.errorText,
    iconNeutral: iconNeutral ?? this.iconNeutral,
    iconPrimary: iconPrimary ?? this.iconPrimary,
    iconSecondary: iconSecondary ?? this.iconSecondary,
    iconDisabled: iconDisabled ?? this.iconDisabled,
    textBrand: textBrand ?? this.textBrand,
    iconBrand: iconBrand ?? this.iconBrand,
    surfaceBrand: surfaceBrand ?? this.surfaceBrand,
    surfaceBrandSecondary: surfaceBrandSecondary ?? this.surfaceBrandSecondary,
    surfaceSelected: surfaceSelected ?? this.surfaceSelected,
    surfaceDisabled: surfaceDisabled ?? this.surfaceDisabled,
    borderBrand: borderBrand ?? this.borderBrand,
    dividerColor: dividerColor ?? this.dividerColor,
    trackColor: trackColor ?? this.trackColor,
    actionPrimary: actionPrimary ?? this.actionPrimary,
    textOnPrimary: textOnPrimary ?? this.textOnPrimary,
    iconOnPrimary: iconOnPrimary ?? this.iconOnPrimary,
    textOnSecondary: textOnSecondary ?? this.textOnSecondary,
  );

  @override
  ThemeExtension<AppColors> lerp(
    covariant ThemeExtension<AppColors>? other,
    double t,
  ) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBackgroundColor: Color.lerp(
        scaffoldBackgroundColor,
        other.scaffoldBackgroundColor,
        t,
      )!,
      secondaryScaffoldBackgroundColor: Color.lerp(
        secondaryScaffoldBackgroundColor,
        other.secondaryScaffoldBackgroundColor,
        t,
      )!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      iconNeutral: Color.lerp(iconNeutral, other.iconNeutral, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      iconDisabled: Color.lerp(iconDisabled, other.iconDisabled, t)!,
      textBrand: Color.lerp(textBrand, other.textBrand, t)!,
      iconBrand: Color.lerp(iconBrand, other.iconBrand, t)!,
      surfaceBrand: Color.lerp(surfaceBrand, other.surfaceBrand, t)!,
      surfaceBrandSecondary: Color.lerp(
        surfaceBrandSecondary,
        other.surfaceBrandSecondary,
        t,
      )!,
      surfaceSelected: Color.lerp(surfaceSelected, other.surfaceSelected, t)!,
      surfaceDisabled: Color.lerp(surfaceDisabled, other.surfaceDisabled, t)!,
      borderBrand: Color.lerp(borderBrand, other.borderBrand, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
      trackColor: Color.lerp(trackColor, other.trackColor, t)!,
      actionPrimary: Color.lerp(actionPrimary, other.actionPrimary, t)!,
      textOnPrimary: Color.lerp(textOnPrimary, other.textOnPrimary, t)!,
      iconOnPrimary: Color.lerp(iconOnPrimary, other.iconOnPrimary, t)!,
      textOnSecondary: Color.lerp(textOnSecondary, other.textOnSecondary, t)!,
    );
  }

  static const AppColors light = AppColors(
    scaffoldBackgroundColor: AppColorsLight.scaffoldBackgroundColor,
    secondaryScaffoldBackgroundColor:
        AppColorsLight.secondaryScaffoldBackgroundColor,
    primary: AppColorsLight.primary,
    secondary: AppColorsLight.secondary,
    textPrimary: AppColorsLight.textPrimary,
    textSecondary: AppColorsLight.textSecondary,
    textDisabled: AppColorsLight.textDisabled,
    errorText: AppColorsLight.errorText,
    iconNeutral: AppColorsLight.iconNeutral,
    iconPrimary: AppColorsLight.iconPrimary,
    iconSecondary: AppColorsLight.iconSecondary,
    iconDisabled: AppColorsLight.iconDisabled,
    textBrand: AppColorsLight.textBrand,
    iconBrand: AppColorsLight.iconBrand,
    surfaceBrand: AppColorsLight.surfaceBrand,
    surfaceBrandSecondary: AppColorsLight.surfaceBrandSecondary,
    surfaceSelected: AppColorsLight.surfaceSelected,
    surfaceDisabled: AppColorsLight.surfaceDisabled,
    borderBrand: AppColorsLight.borderBrand,
    dividerColor: AppColorsLight.dividerColor,
    trackColor: AppColorsLight.trackColor,
    actionPrimary: AppColorsLight.actionPrimary,
    textOnPrimary: AppColorsLight.textOnPrimary,
    iconOnPrimary: AppColorsLight.iconOnPrimary,
    textOnSecondary: AppColorsLight.textOnSecondary,
  );

  static const AppColors dark = AppColors(
    scaffoldBackgroundColor: AppColorsDark.scaffoldBackgroundColor,
    secondaryScaffoldBackgroundColor:
        AppColorsDark.secondaryScaffoldBackgroundColor,
    primary: AppColorsDark.primary,
    secondary: AppColorsDark.secondary,
    textPrimary: AppColorsDark.textPrimary,
    textSecondary: AppColorsDark.textSecondary,
    textDisabled: AppColorsDark.textDisabled,
    errorText: AppColorsDark.errorText,
    iconNeutral: AppColorsDark.iconNeutral,
    iconPrimary: AppColorsDark.iconPrimary,
    iconSecondary: AppColorsDark.iconSecondary,
    iconDisabled: AppColorsDark.iconDisabled,
    textBrand: AppColorsDark.textBrand,
    iconBrand: AppColorsDark.iconBrand,
    surfaceBrand: AppColorsDark.surfaceBrand,
    surfaceBrandSecondary: AppColorsDark.surfaceBrandSecondary,
    surfaceSelected: AppColorsDark.surfaceSelected,
    surfaceDisabled: AppColorsDark.surfaceDisabled,
    borderBrand: AppColorsDark.borderBrand,
    dividerColor: AppColorsDark.dividerColor,
    trackColor: AppColorsDark.trackColor,
    actionPrimary: AppColorsDark.actionPrimary,
    textOnPrimary: AppColorsDark.textOnPrimary,
    iconOnPrimary: AppColorsDark.iconOnPrimary,
    textOnSecondary: AppColorsDark.textOnSecondary,
  );
}
