import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_pressable.dart';

class DhikrRepeatIntervalCard extends StatelessWidget {
  const DhikrRepeatIntervalCard({
    required this.minutes,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final int minutes;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;

    return AppInsetCard(
      padding: EdgeInsets.all(AppSize.p6),
      child: Column(
        children: [
          Text(
            AppStrings.dhikrRepeatIntervalQuestion,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500Secondary(context),
          ),
          AppGap.h(AppSize.p6),
          Row(
            children: [
              // Down
              _StepButton(
                icon: AppIcons.minus,
                semanticLabel: AppStrings.dhikrRepeatIntervalDecrease,
                onPressed: canDecrease ? onDecrease : null,
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: reduceMotion ? Duration.zero : AppDurations.ms150,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: AppConstants.popupStartScale,
                          end: 1,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Container(
                      key: ValueKey<int>(minutes),
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSize.p16,
                        vertical: AppSize.p4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSize.r12),
                        border: Border.all(
                          width: AppSize.borderWidth,
                          color: context.color.borderBrand,
                        ),
                      ),
                      child: Text(
                        AppStrings.dhikrRepeatIntervalValue(minutes),
                        maxLines: AppConstants.maxOneLine,
                        style: AppTextStyles.font14W700Brand(context),
                      ),
                    ),
                  ),
                ),
              ),

              // Up
              _StepButton(
                icon: AppIcons.add,
                semanticLabel: AppStrings.dhikrRepeatIntervalIncrease,
                onPressed: canIncrease ? onIncrease : null,
              ),
            ],
          ),
          AppGap.h(AppSize.p4),
          Text(
            AppStrings.dhikrRepeatIntervalHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500Secondary(context),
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
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AppPressable(
      onPressed: onPressed,
      enabled: enabled,
      semanticLabel: semanticLabel,
      child: Container(
        width: AppSize.h48,
        height: AppSize.h48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled
              ? context.color.surfaceBrand
              : context.color.surfaceDisabled,
        ),
        child: Icon(
          icon,
          size: AppSize.icon20,
          color: enabled
              ? context.color.textOnPrimary
              : context.color.iconDisabled,
        ),
      ),
    );
  }
}
