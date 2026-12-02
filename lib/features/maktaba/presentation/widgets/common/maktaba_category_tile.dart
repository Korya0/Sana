import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/maktaba_category_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

class MaktabaCategoryTile extends StatelessWidget {
  const MaktabaCategoryTile({
    required this.category,
    required this.onPressed,
    super.key,
  });

  final MaktabaCategoryEntity category;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final title = maktabaCategoryTitle(category.category);
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: AppStrings.maktabaCategorySemantics(title, category.count),
      excludeChildSemantics: true,
      child: AppSectionCard(
        padding: EdgeInsets.all(AppSize.p12),
        child: Row(
          children: [
            // Category icon
            Container(
              width: AppSize.w40,
              height: AppSize.w40,
              decoration: BoxDecoration(
                color: context.color.surfaceBrand,
                borderRadius: BorderRadius.circular(AppSize.r12),
              ),
              child: Icon(
                maktabaCategoryIcon(category.category),
                size: AppSize.icon20,
                color: context.color.iconBrand,
              ),
            ),
            AppGap.w(AppSize.p12),

            // Title and count
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: AppConstants.maxTwoLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  AppGap.h(AppSize.p2),
                  Text(
                    AppStrings.maktabaBooksCount(category.count),
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W500Secondary(context),
                  ),
                ],
              ),
            ),
            AppGap.w(AppSize.p8),

            // Open indicator
            Icon(
              AppIcons.arrowForward,
              size: AppSize.icon20,
              color: context.color.iconSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
