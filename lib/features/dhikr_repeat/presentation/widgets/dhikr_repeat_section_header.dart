import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class DhikrRepeatSectionHeader extends StatelessWidget {
  const DhikrRepeatSectionHeader({
    required this.title,
    super.key,
    this.trailingLabel,
  });

  final String title;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // Accent bar
      Container(
        width: AppSize.w4,
        height: AppSize.h18,
        decoration: BoxDecoration(
          color: context.color.primary,
          borderRadius: BorderRadius.circular(AppSize.r4),
        ),
      ),
      AppGap.w(AppSize.p8),

      // Title
      Expanded(
        child: Text(
          title,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font16W700Primary(context),
        ),
      ),

      // Count on the opposite side
      if (trailingLabel != null) ...[
        AppGap.w(AppSize.p8),
        Text(
          trailingLabel!,
          maxLines: AppConstants.maxOneLine,
          style: AppTextStyles.font12W500Secondary(context),
        ),
      ],
    ],
  );
}
