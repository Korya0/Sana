import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';

/// One line card for a permission the reminder still needs.
class DhikrRepeatPermissionCard extends StatelessWidget {
  const DhikrRepeatPermissionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onOpen,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p8,
    ),
    child: Row(
      children: [
        Icon(icon, size: AppSize.icon20, color: context.color.iconPrimary),
        AppGap.w(AppSize.p8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W700Primary(context),
              ),
              Text(
                body,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),
        AppButton(
          label: AppStrings.dhikrRepeatOpen,
          variant: AppButtonVariant.secondary,
          onPressed: onOpen,
        ),
      ],
    ),
  );
}
