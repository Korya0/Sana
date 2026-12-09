import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';

/// One missing permission as a single compact line: the icon, the reason and a
/// small action. It sits inside a screen without taking the screen over, which
/// is how the reminder screen shows a missing permission.
class AppPermissionCard extends StatelessWidget {
  const AppPermissionCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return AppInsetCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p12,
        vertical: AppSize.p8,
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: AppSize.h40,
            height: AppSize.h40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: AppSize.borderWidth,
                color: colors.dividerColor,
              ),
            ),
            child: Icon(icon, size: AppSize.icon20, color: colors.iconBrand),
          ),
          AppGap.w(AppSize.p12),

          // Why it is needed
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font14W700Primary(context),
                ),
                AppGap.h(AppSize.p2),
                Text(
                  message,
                  maxLines: AppConstants.maxTwoLines,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.font12W500Secondary(context),
                ),
              ],
            ),
          ),
          AppGap.w(AppSize.p8),

          // Action
          AppButton(
            label: actionLabel,
            variant: AppButtonVariant.secondary,
            isCompact: true,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
