import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';

/// Shown when the app wide notification budget is full.
class DhikrRepeatLimitCard extends StatelessWidget {
  const DhikrRepeatLimitCard({required this.onManage, super.key});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    borderColor: context.color.errorText,
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p8,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              AppIcons.error,
              size: AppSize.icon20,
              color: context.color.errorText,
            ),
            AppGap.w(AppSize.p8),
            Expanded(
              child: Text(
                AppStrings.notificationLimitReached,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W700Error(context),
              ),
            ),
          ],
        ),
        AppGap.h(AppSize.p6),
        Row(
          children: [
            Expanded(
              child: Text(
                AppStrings.dhikrRepeatLimitBody,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
            AppGap.w(AppSize.p8),
            AppButton(
              label: AppStrings.dhikrRepeatManageReminders,
              variant: AppButtonVariant.secondary,
              onPressed: onManage,
            ),
          ],
        ),
      ],
    ),
  );
}
