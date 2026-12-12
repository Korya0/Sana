import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_marquee_text.dart';
import 'package:sana/core/widgets/app_pressable.dart';

class AppIconLabelButton extends StatelessWidget {
  const AppIconLabelButton({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onPressed,
    super.key,
    this.onLongPress,
    this.semanticLabel,
    this.iconColor,
    this.labelColor,
    this.labelFontSize,
    this.iconSize,
    this.minWidth,
    this.isFilled = true,
    this.fitsLabel = false,
  }) : assert((icon == null) != (iconWidget == null)),
       assert(iconSize == null || iconSize >= 0),
       assert(labelFontSize == null || labelFontSize >= 0),
       assert(minWidth == null || minWidth >= 0);

  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final Color? iconColor;
  final Color? labelColor;
  final double? labelFontSize;
  final double? iconSize;
  final double? minWidth;
  final bool isFilled;

  /// Shrinks the label to the button instead of scrolling it, for toolbars
  /// that must show every label in full at phone widths.
  final bool fitsLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    if ((icon == null) == (iconWidget == null)) {
      // The assert only runs in debug; this throw is the release guard.
      throw ArgumentError('Provide exactly one of icon or iconWidget.');
    }

    final resolvedIconColor = enabled
        ? iconColor ??
              (isFilled
                  ? context.color.iconOnPrimary
                  : context.color.iconNeutral)
        : context.color.iconDisabled;
    final defaultLabelStyle = enabled
        ? isFilled
              ? AppTextStyles.font11W700OnPrimary(context)
              : AppTextStyles.font11W700Primary(context)
        : AppTextStyles.font11W500Disabled(context);
    final iconData = icon;
    final leadingIcon =
        iconWidget ??
        Icon(
          iconData,
          size: iconSize ?? AppSize.icon16,
          color: resolvedIconColor,
        );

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
            leadingIcon,
            AppGap.h(AppSize.p4),
            SizedBox(
              height: AppSize.h18,
              child: Center(
                child: fitsLabel
                    ? FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: AppConstants.maxOneLine,
                          softWrap: false,
                          style: AppTextStyles.withOverrides(
                            defaultLabelStyle,
                            color: labelColor,
                            fontSize: labelFontSize,
                          ),
                        ),
                      )
                    : AppMarqueeText(
                        text: label,
                        style: AppTextStyles.withOverrides(
                          defaultLabelStyle,
                          color: labelColor,
                          fontSize: labelFontSize,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
