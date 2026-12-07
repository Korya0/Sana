import 'package:flutter/material.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';

class AppTimePicker {
  const AppTimePicker._();

  // Show themed time picker
  static Future<TimeOfDay?> show(
    BuildContext context, {
    TimeOfDay? initialTime,
  }) {
    return showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      builder: (context, child) {
        // Resolve theme colors inside the overlay builder so an open picker
        // follows a live theme switch.
        final colors = context.color;
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: colors.primary,
              onPrimary: colors.textOnPrimary,
              surface: colors.secondaryScaffoldBackgroundColor,
              onSurface: colors.textPrimary,
            ),
            timePickerTheme: TimePickerThemeData(
              backgroundColor: colors.secondaryScaffoldBackgroundColor,
              hourMinuteTextColor: colors.textPrimary,
              hourMinuteColor: colors.surfaceDisabled,
              dayPeriodColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.primary
                    : AppColorsCommon.transparent,
              ),
              dayPeriodTextColor: WidgetStateColor.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.textOnPrimary
                    : colors.textPrimary,
              ),
              dialHandColor: colors.primary,
              dialBackgroundColor: colors.surfaceDisabled,
              entryModeIconColor: colors.iconBrand,
              helpTextStyle: AppTextStyles.font14W500Secondary(context),
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
