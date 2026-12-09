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
                icon: AppIcons.minusSign,
                semanticLabel: AppStrings.dhikrRepeatIntervalDecrease,
                onPressed: canDecrease ? onDecrease : null,
              ),
              Expanded(
                child: Center(
                  child: AnimatedSwitcher(
                    duration: reduceMotion ? Duration.zero : AppDurations.ms160,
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
                        horizontal: AppSize.p12,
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
                icon: AppIcons.plusSign,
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
    return _PressScale(
      child: AppPressable(
        onPressed: onPressed,
        enabled: enabled,
        semanticLabel: semanticLabel,
        // The disc stays small, as the board draws it; the tap box around
        // it keeps the 48 floor.
        child: SizedBox(
          width: AppSize.p48,
          height: AppSize.p48,
          child: Center(
            child: Container(
              width: AppSize.icon32,
              height: AppSize.icon32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: enabled
                    ? context.color.surfaceBrand
                    : context.color.surfaceDisabled,
              ),
              child: Icon(
                icon,
                size: AppSize.icon16,
                color: enabled
                    ? context.color.textOnPrimary
                    : context.color.iconDisabled,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The approved press: the button gives a little while it is held
class _PressScale extends StatefulWidget {
  const _PressScale({required this.child});

  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _pressed ? AppConstants.pressScale : AppConstants.scaleNormal,
      duration: context.shouldReduceMotion ? Duration.zero : AppDurations.ms160,
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}
