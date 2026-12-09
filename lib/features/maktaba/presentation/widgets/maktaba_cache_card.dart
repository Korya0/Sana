import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';

class MaktabaCacheCard extends StatelessWidget {
  const MaktabaCacheCard({
    required this.megabytes,
    required this.isBusy,
    this.onClear,
    super.key,
  });

  final double megabytes;
  final bool isBusy;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.all(AppSize.p12),
    child: Row(
      children: [
        // Download mark
        Container(
          width: AppSize.w40,
          height: AppSize.w40,
          decoration: BoxDecoration(
            color: context.color.surfaceBrand,
            borderRadius: BorderRadius.circular(AppSize.r12),
          ),
          child: Icon(
            AppIcons.maktabaCache,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
        ),
        AppGap.w(AppSize.p12),

        // Size
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.maktabaDownloadedTitle,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font14W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                isBusy
                    ? AppStrings.maktabaCalculating
                    : AppStrings.maktabaCacheSize(
                        megabytes.toStringAsFixed(1),
                      ),
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),

        // Clear
        AppTextButton(label: AppStrings.maktabaClear, onPressed: onClear),
      ],
    ),
  );
}
