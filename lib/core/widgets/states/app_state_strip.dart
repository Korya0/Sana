import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';

class AppStateStrip extends StatelessWidget {
  const AppStateStrip({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppPressable(
    onPressed: onRetry,
    semanticLabel: message,
    child: AppInsetCard(
      width: double.infinity,
      height: AppSize.h44,
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: Row(
        children: [
          Icon(
            AppIcons.refresh,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
          AppGap.w(AppSize.p8),
          Expanded(
            child: Text(
              message,
              maxLines: AppConstants.maxOneLine,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.font12W700Primary(context),
            ),
          ),
          AppGap.w(AppSize.p8),
          Icon(
            AppIcons.error,
            size: AppSize.icon20,
            color: context.color.iconBrand,
          ),
        ],
      ),
    ),
  );
}
