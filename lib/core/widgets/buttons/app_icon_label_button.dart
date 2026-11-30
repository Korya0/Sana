import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/core/widgets/text/app_marquee_text.dart';

class AppIconLabelButton extends StatelessWidget {
  const AppIconLabelButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.onLongPress,
    this.semanticLabel,
    this.minWidth,
    this.isFilled = true,
  }) : assert(minWidth == null || minWidth >= 0);

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double? minWidth;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return AppPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel ?? label,
      excludeChildSemantics: true,
      child: Container(
        height: AppSize.h64,
        constraints: BoxConstraints(minWidth: minWidth ?? AppSize.w88),
        padding: EdgeInsets.all(AppSize.p4),
        decoration: isFilled
            ? BoxDecoration(
                color: enabled
                    ? context.color.actionPrimary
                    : context.color.surfaceDisabled,
                borderRadius: BorderRadius.circular(AppSize.r16),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppSize.icon16,
              color: enabled
                  ? isFilled
                        ? context.color.iconOnPrimary
                        : context.color.iconNeutral
                  : context.color.iconDisabled,
            ),
            AppGap.h(AppSize.p4),
            SizedBox(
              height: AppSize.h18,
              child: AppMarqueeText(
                text: label,
                style: enabled
                    ? isFilled
                          ? AppTextStyles.font11W700OnPrimary(context)
                          : AppTextStyles.font11W700Primary(context)
                    : AppTextStyles.font11W500Disabled(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
