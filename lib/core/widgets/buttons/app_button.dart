import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_pressable.dart';

enum AppButtonVariant { primary, secondary, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.isExpanded = false,
    this.isCompact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isExpanded;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final height = isCompact
        ? AppSize.h40
        : math.max(AppSize.h48, AppConstants.minTapTarget);
    final isPrimary = variant == AppButtonVariant.primary;
    final isDestructive = variant == AppButtonVariant.destructive;
    final isFilled = isPrimary || isDestructive;
    final labelStyle = switch ((variant, isCompact)) {
      (AppButtonVariant.destructive, true) => AppTextStyles.font12W700White(
        context,
      ),
      (AppButtonVariant.destructive, false) => AppTextStyles.font14W700White(
        context,
      ),
      (AppButtonVariant.primary, true) => AppTextStyles.font12W700OnPrimary(
        context,
      ),
      (AppButtonVariant.primary, false) => AppTextStyles.font14W700OnPrimary(
        context,
      ),
      (AppButtonVariant.secondary, true) => AppTextStyles.font12W700Brand(
        context,
      ),
      (AppButtonVariant.secondary, false) => AppTextStyles.font14W700Brand(
        context,
      ),
    };

    final decoration = isFilled
        ? BoxDecoration(
            color: isDestructive
                ? AppColorsCommon.errorColor
                : context.color.actionPrimary,
            borderRadius: BorderRadius.circular(AppSize.r16),
          )
        : BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.r16),
            border: Border.all(
              color: context.color.actionPrimary,
              width: AppSize.borderWidth,
            ),
          );

    // Buttons fade as one control: fill, border and label dim together.
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      disabledOpacity: AppConstants.opacityDisabled,
      child: Container(
        width: isExpanded ? double.infinity : null,
        height: height,
        decoration: decoration,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? AppSize.p12 : AppSize.p16,
          ),
          child: Center(
            widthFactor: isExpanded ? null : 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Label
                Flexible(
                  child: Text(
                    label,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: labelStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
