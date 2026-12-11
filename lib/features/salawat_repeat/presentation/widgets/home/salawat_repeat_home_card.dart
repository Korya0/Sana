import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';

class SalawatRepeatHomeCard extends StatelessWidget {
  const SalawatRepeatHomeCard({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onPressed,
    semanticLabel: AppStrings.salawatRepeatTitle,
    semanticValue: AppStrings.salawatRepeatHomeHint,
    excludeChildSemantics: true,
    child: AppInsetCard(
      padding: EdgeInsets.symmetric(
        horizontal: AppSize.p12,
        vertical: AppSize.p16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mark
          Container(
            width: AppSize.w40,
            height: AppSize.h40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: AppSize.borderWidth,
                color: context.color.borderBrand,
              ),
            ),
            child: Icon(
              AppIcons.refresh,
              size: AppSize.icon20,
              color: context.color.iconBrand,
            ),
          ),
          AppGap.h(AppSize.p8),

          // Title
          Text(
            AppStrings.salawatRepeatTitle,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.font14W700Primary(context),
          ),
          AppGap.h(AppSize.p2),

          // What it does
          Text(
            AppStrings.salawatRepeatHomeHint,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500Secondary(context),
          ),
        ],
      ),
    ),
  );
}
