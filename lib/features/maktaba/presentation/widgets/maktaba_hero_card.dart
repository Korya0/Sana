import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';

class MaktabaHeroCard extends StatelessWidget {
  const MaktabaHeroCard({
    required this.totalBooks,
    required this.onHide,
    super.key,
  });

  final int totalBooks;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) => AppSectionCard(
    child: Row(
      children: [
        // Library mark
        Container(
          width: AppSize.w52,
          height: AppSize.w52,
          decoration: BoxDecoration(
            color: context.color.surfaceBrand,
            borderRadius: BorderRadius.circular(AppSize.r16),
          ),
          child: Icon(
            AppIcons.maktaba,
            size: AppSize.icon24,
            color: context.color.iconBrand,
          ),
        ),
        AppGap.w(AppSize.p12),

        // Total and explanation
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.maktabaTotalBooks(totalBooks),
                style: AppTextStyles.font20W700Primary(context),
              ),
              AppGap.h(AppSize.p4),
              Text(
                AppStrings.maktabaHomeIntro,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),

        // Delete the card for good
        AppIconButton(
          icon: AppIcons.close,
          size: AppSize.icon20,
          tooltip: AppStrings.close,
          onPressed: onHide,
        ),
      ],
    ),
  );
}
