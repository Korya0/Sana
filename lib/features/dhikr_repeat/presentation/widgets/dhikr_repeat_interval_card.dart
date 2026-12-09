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

/// The reminder's rhythm: one card with its own title, one line about the
/// range, and one pill holding the minus, the value and the plus.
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
      padding: EdgeInsets.all(AppSize.p16),
      child: Column(
        children: [
          Text(
            AppStrings.dhikrRepeatIntervalTitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.font14W700Primary(context),
          ),
          AppGap.h(AppSize.p4),
          Text(
            AppStrings.dhikrRepeatIntervalHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500Secondary(context),
          ),
          AppGap.h(AppSize.p12),

          // One pill: minus on the right of the reading direction, the value
          // in the middle, plus on the left
          Container(
            height: AppSize.h48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSize.circularRadius),
              border: Border.all(
                width: AppSize.borderWidth,
                color: context.color.dividerColor,
              ),
            ),
            child: Row(
              children: [
                _StepButton(
                  icon: AppIcons.minusSign,
                  semanticLabel: AppStrings.dhikrRepeatIntervalDecrease,
                  onPressed: canDecrease ? onDecrease : null,
                ),
                const _PillDivider(),
                Expanded(
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : AppDurations.ms160,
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
                      child: Text(
                        AppStrings.dhikrRepeatIntervalValue(minutes),
                        key: ValueKey<int>(minutes),
                        maxLines: AppConstants.maxOneLine,
                        style: AppTextStyles.font14W700Primary(context),
                      ),
                    ),
                  ),
                ),
                const _PillDivider(),
                _StepButton(
                  icon: AppIcons.plusSign,
                  semanticLabel: AppStrings.dhikrRepeatIntervalIncrease,
                  onPressed: canIncrease ? onIncrease : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The hairline that separates the two steps from the value
class _PillDivider extends StatelessWidget {
  const _PillDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.borderWidth,
    height: AppSize.h18,
    color: context.color.dividerColor,
  );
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
        // The tap box keeps the 48 floor inside the pill's height
        child: SizedBox(
          width: AppSize.p48,
          height: AppSize.h48,
          child: Center(
            child: Icon(
              icon,
              size: AppSize.icon20,
              color: enabled
                  ? context.color.iconPrimary
                  : context.color.iconDisabled,
            ),
          ),
        ),
      ),
    );
  }
}

// The approved press: the step gives a little while it is held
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
