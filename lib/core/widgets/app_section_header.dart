import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    required this.title,
    super.key,
    this.trailing,
    this.showAccent = true,
    this.titleStyle,
  });

  final String title;
  final Widget? trailing;

  // The accent bar is the app's default; a screen that was approved without
  // it turns it off instead of writing its own header
  final bool showAccent;

  // Defaults to the app's title style
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // Accent bar
      if (showAccent) ...[
        Container(
          width: AppSize.w4,
          height: AppSize.h18,
          decoration: BoxDecoration(
            color: context.color.primary,
            borderRadius: BorderRadius.circular(AppSize.r4),
          ),
        ),
        AppGap.w(AppSize.p8),
      ],

      // Title
      Expanded(
        child: Text(
          title,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: titleStyle ?? AppTextStyles.font16W700Primary(context),
        ),
      ),

      // Optional trailing action on the opposite side.
      if (trailing != null) ...[
        AppGap.w(AppSize.p8),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppSize.w48),
          child: trailing!,
        ),
      ],
    ],
  );
}
