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

  // The approved render's pill: two 48 dp step zones, a 72 dp value zone and
  // the two hairlines make its 170 dp width, and its 38 dp height is the
  // 40 dp token less the border it carries. The tap boxes keep the 48 floor
  // and reach one p8 past the pill's edge, which is what puts the glyphs 16 dp
  // in from it; the hairlines sit 33 dp in from the edge, an off-scale render
  // value logged in docs/decisions.md.
  static double get _pillWidth =>
      AppSize.w48 * 2 + AppSize.w72 + AppSize.borderWidth * 2;
  static double get _hitInset => AppSize.p8;
  static double get _hairlineInset => AppSize.p32 + AppSize.borderWidth;
  static double get _pillHeight => AppSize.h40 - AppSize.p2;
  static double get _pillInset => (AppSize.h48 - _pillHeight) / 2;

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

          // One pill the way the render draws it: minus on the right of the
          // reading direction, the value between two full-height hairlines,
          // plus on the left
          Center(
            child: SizedBox(
              width: _pillWidth + _hitInset * 2,
              height: AppSize.h48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: _pillWidth,
                    height: _pillHeight,
                    decoration: BoxDecoration(
                      color: context.color.surfaceDisabled,
                      borderRadius: BorderRadius.circular(AppSize.r12),
                      border: Border.all(
                        width: AppSize.borderWidth,
                        color: context.color.dividerColor,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: _hitInset + _hairlineInset,
                    top: _pillInset,
                    bottom: _pillInset,
                    child: const _PillDivider(),
                  ),
                  PositionedDirectional(
                    end: _hitInset + _hairlineInset,
                    top: _pillInset,
                    bottom: _pillInset,
                    child: const _PillDivider(),
                  ),
                  Center(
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
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.font14W700Primary(context),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    child: _StepButton(
                      icon: AppIcons.minusSign,
                      semanticLabel: AppStrings.dhikrRepeatIntervalDecrease,
                      onPressed: canDecrease ? onDecrease : null,
                    ),
                  ),
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    bottom: 0,
                    child: _StepButton(
                      icon: AppIcons.plusSign,
                      semanticLabel: AppStrings.dhikrRepeatIntervalIncrease,
                      onPressed: canIncrease ? onIncrease : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// The hairline that separates the two steps from the value, drawn the pill's
// full height the way the render draws it
class _PillDivider extends StatelessWidget {
  const _PillDivider();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppSize.borderWidth,
    child: ColoredBox(color: context.color.dividerColor),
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
              size: AppSize.icon12,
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
