import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_pressable.dart';

/// Bar counter: `[ + ] | value | [ − ]`, fixed LTR so plus stays left.
///
/// Presentation only; the caller owns [value] and handles the callbacks.
class DhikrRepeatCounterStepper extends StatelessWidget {
  const DhikrRepeatCounterStepper({
    required this.value,
    required this.label,
    this.onIncrement,
    this.onDecrement,
    super.key,
  });

  final int value;
  final String label;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.color;

    return Container(
      height: AppSize.h40,
      decoration: BoxDecoration(
        color: colors.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r8),
        border: Border.all(
          width: AppSize.borderWidth,
          color: colors.dividerColor,
        ),
      ),
      // Fixed LTR: a counter island, plus stays left even under RTL
      child: Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepButton(
            icon: AppIcons.plusSign,
            semanticLabel: AppStrings.dhikrRepeatIntervalIncrease,
            color: colors.iconBrand,
            onPressed: onIncrement,
          ),
          _StepDivider(color: colors.dividerColor),
          Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSize.p8),
                child: Text(
                  '$value $label',
                  maxLines: AppConstants.maxOneLine,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font11W700Primary(context),
                ),
              ),
            ),
          ),
          _StepDivider(color: colors.dividerColor),
          _StepButton(
            icon: AppIcons.minusSign,
            semanticLabel: AppStrings.dhikrRepeatIntervalDecrease,
            color: colors.iconSecondary,
            onPressed: onDecrement,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.semanticLabel,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final effective = onPressed == null
        ? color.withValues(alpha: AppConstants.opacityDisabled)
        : color;

    // Visual segment is compact; the touch target stays 48 by overflow
    return SizedBox(
      width: AppSize.h40,
      child: OverflowBox(
        minWidth: AppSize.h48,
        maxWidth: AppSize.h48,
        minHeight: AppSize.h48,
        maxHeight: AppSize.h48,
        alignment: Alignment.center,
        child: AppPressable(
          onPressed: onPressed,
          semanticLabel: semanticLabel,
          child: Center(
            child: Icon(icon, size: AppSize.icon12, color: effective),
          ),
        ),
      ),
    );
  }
}

class _StepDivider extends StatelessWidget {
  const _StepDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.center,
    child: Container(
      width: AppSize.borderWidth,
      height: AppSize.h30,
      color: color,
    ),
  );
}
