import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/app_routes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';

// Entry to «كتبي», the list of every downloaded book
class MaktabaMyBooksEntryCard extends StatelessWidget {
  const MaktabaMyBooksEntryCard({super.key});

  @override
  Widget build(BuildContext context) => AppSectionCard(
    padding: EdgeInsets.zero,
    child: AppPressable(
      onPressed: () => context.push(AppRoutes.maktabaMyBooksView),
      semanticLabel: AppStrings.maktabaMyBooks,
      excludeChildSemantics: true,
      child: Padding(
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
                AppIcons.maktabaDownload,
                size: AppSize.icon20,
                color: context.color.iconBrand,
              ),
            ),
            AppGap.w(AppSize.p12),

            // Title and explanation
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.maktabaMyBooks,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  AppGap.h(AppSize.p2),
                  Text(
                    AppStrings.maktabaMyBooksSubtitle,
                    maxLines: AppConstants.maxTwoLines,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font12W500Secondary(context),
                  ),
                ],
              ),
            ),
            AppGap.w(AppSize.p8),
            Icon(
              AppIcons.arrowForward,
              size: AppSize.icon20,
              color: context.color.iconNeutral,
            ),
          ],
        ),
      ),
    ),
  );
}
