import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppStateHeader extends StatelessWidget {
  const AppStateHeader({
    required this.icon,
    required this.iconSize,
    required this.title,
    required this.message,
    required this.iconBeside,
    required this.titleStyle,
    super.key,
    this.iconAnimation = kAlwaysCompleteAnimation,
  });

  final IconData icon;
  final double iconSize;
  final String title;
  final String? message;
  final bool iconBeside;
  final TextStyle titleStyle;
  final Animation<double> iconAnimation;

  // Builds header
  @override
  Widget build(BuildContext context) {
    // Icon pops in from a smaller size
    final iconWidget = AnimatedBuilder(
      animation: iconAnimation,
      builder: (context, child) => Transform.scale(
        scale:
            AppConstants.stateIconStartScale +
            (AppConstants.scaleNormal - AppConstants.stateIconStartScale) *
                iconAnimation.value,
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
      child: Icon(icon, size: iconSize, color: context.color.iconBrand),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title
        Text(
          title,
          maxLines: AppConstants.maxTwoLines,
          overflow: TextOverflow.ellipsis,
          style: titleStyle,
        ),
        if (message != null) ...[
          AppGap.h(AppSize.p8),

          // Message
          Text(
            message!,
            maxLines: AppConstants.maxTwoLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ],
      ],
    );

    if (iconBeside) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          iconWidget,
          AppGap.w(AppSize.p12),
          Expanded(child: texts),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [iconWidget, AppGap.h(AppSize.p16), texts],
    );
  }
}
