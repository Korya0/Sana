import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

enum AppButtonVariant { primary, secondary, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = AppButtonVariant.primary,
    this.isExpanded = false,
    this.isCompact = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isExpanded;
  final bool isCompact;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final height = isCompact
        ? AppSize.h40
        : math.max(AppSize.h48, AppConstants.minTapTarget);
    final enabled = onPressed != null;
    final isPrimary = variant == AppButtonVariant.primary;
    final isDestructive = variant == AppButtonVariant.destructive;
    final isFilled = isPrimary || isDestructive;
    final labelStyle = isFilled
        ? (isDestructive
              ? (isCompact
                    ? AppTextStyles.font12W700White(context)
                    : AppTextStyles.font14W700White(context))
              : (isCompact
                    ? AppTextStyles.font12W700OnPrimary(context)
                    : AppTextStyles.font14W700OnPrimary(context)))
        : isCompact
        ? AppTextStyles.font12W700Brand(context)
        : AppTextStyles.font14W700Brand(context);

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

    final foregroundColor = isFilled
        ? isDestructive
              ? AppColorsCommon.white
              : context.color.iconOnPrimary
        : context.color.iconBrand;

    return Opacity(
      opacity: enabled
          ? AppConstants.opacityFull
          : AppConstants.opacityDisabled,
      // Buttons fade as one control: fill, border and label dim together.
      child: AppPressable(
        onPressed: onPressed,
        semanticLabel: label,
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
                  // Icon
                  if (icon != null) ...[
                    Icon(icon, size: AppSize.icon16, color: foregroundColor),
                    AppGap.w(AppSize.p8),
                  ],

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
      ),
    );
  }
}
