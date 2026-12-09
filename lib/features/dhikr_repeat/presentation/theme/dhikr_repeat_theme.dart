import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/app_colors.dart';
import 'package:sana/features/dhikr_repeat/presentation/theme/dhikr_repeat_palette.dart';

/// Applies the board's brand to this feature's surfaces.
///
/// Dark already matches the board, so only the light theme is adjusted: the
/// brand tokens of the app colors are swapped for the board's gold, and every
/// widget keeps reading the same tokens through `context.color`.
abstract final class DhikrRepeatTheme {
  DhikrRepeatTheme._();

  // Theme for the feature surfaces under the current one
  static ThemeData of(BuildContext context) {
    final theme = Theme.of(context);
    if (theme.brightness == Brightness.dark) return theme;

    final colors = theme.extension<AppColors>();
    if (colors == null) return theme;

    final brand = colors.copyWith(
      primary: DhikrRepeatPalette.gold,
      actionPrimary: DhikrRepeatPalette.gold,
      surfaceBrand: DhikrRepeatPalette.gold,
      borderBrand: DhikrRepeatPalette.goldBorder,
      textBrand: DhikrRepeatPalette.goldText,
      iconBrand: DhikrRepeatPalette.gold,
      iconPrimary: DhikrRepeatPalette.gold,
      textOnPrimary: DhikrRepeatPalette.onGold,
      iconOnPrimary: DhikrRepeatPalette.onGold,
    );

    // Every other extension stays as it is; only the brand tokens change
    return theme.copyWith(
      extensions: theme.extensions.values.map<ThemeExtension<dynamic>>(
        (extension) => extension is AppColors ? brand : extension,
      ),
    );
  }
}
