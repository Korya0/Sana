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
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/dhikr_repeat/presentation/theme/dhikr_repeat_theme.dart';

/// The small entry under the reading section on Home.
class DhikrRepeatHomeCard extends StatelessWidget {
  const DhikrRepeatHomeCard({super.key});

  @override
  Widget build(BuildContext context) => Theme(
    data: DhikrRepeatTheme.of(context),
    child: AppPressable(
      onPressed: () => context.pushNamed<void>(AppRoutes.dhikrRepeatView),
      semanticLabel: AppStrings.dhikrRepeatTitle,
      semanticValue: AppStrings.dhikrRepeatHomeHint,
      excludeChildSemantics: true,
      child: AppInsetCard(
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
                color: context.color.surfaceDisabled,
              ),
              child: Icon(
                AppIcons.mosque,
                size: AppSize.icon20,
                color: context.color.iconPrimary,
              ),
            ),
            AppGap.w(AppSize.p12),

            // Title and hint
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.dhikrRepeatTitle,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font14W700Primary(context),
                  ),
                  Text(
                    AppStrings.dhikrRepeatHomeHint,
                    maxLines: AppConstants.maxOneLine,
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
              color: context.color.iconSecondary,
            ),
          ],
        ),
      ),
    ),
  );
}
