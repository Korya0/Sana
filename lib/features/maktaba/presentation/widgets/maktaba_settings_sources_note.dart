import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';

class MaktabaSettingsSourcesNote extends StatelessWidget {
  const MaktabaSettingsSourcesNote({super.key});

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p24,
    ),
    sliver: SliverToBoxAdapter(
      child: AppSectionCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              AppIcons.info,
              size: AppSize.icon20,
              color: context.color.iconSecondary,
            ),
            AppGap.w(AppSize.p8),
            Expanded(
              child: Text(
                AppStrings.maktabaSourcesNote,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
