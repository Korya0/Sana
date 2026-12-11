import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.textStyle,
    this.padding,
    this.isExpanded = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? padding;
  final bool isExpanded;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final height = math.max(AppSize.h48, AppConstants.minTapTarget);
    final style = textStyle ?? AppTextStyles.font14W700Primary(context);

    return AppPressable(
      onPressed: onPressed,
      semanticLabel: label,
      disabledOpacity: AppConstants.opacityDisabled,
      child: SizedBox(
        width: isExpanded ? double.infinity : null,
        height: height,
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(horizontal: AppSize.p12),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                if (icon != null) ...[
                  Icon(icon, size: AppSize.icon16, color: style.color),
                  AppGap.w(AppSize.p8),
                ],

                // Label
                Flexible(
                  child: Text(
                    label,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: style,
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
