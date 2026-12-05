import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

class ZikrActionChip extends StatelessWidget {
  const ZikrActionChip({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.expand = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final height = AppSize.h48 < AppConstants.minTapTarget
        ? AppConstants.minTapTarget
        : AppSize.h48;
    final radius = BorderRadius.circular(AppSize.r12);

    return Container(
      height: height,
      width: expand ? double.infinity : null,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: context.color.dividerColor,
          width: AppSize.borderWidth,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: AppPressable(
          onPressed: onPressed,
          semanticLabel: label,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSize.p8),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: AppSize.icon20,
                  color: context.color.iconNeutral,
                ),
                AppGap.w(AppSize.p8),
                if (expand)
                  Flexible(
                    child: Text(
                      label,
                      maxLines: AppConstants.maxOneLine,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.font12W700Primary(context),
                    ),
                  )
                else
                  Text(
                    label,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W700Primary(context),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
