import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_section_card.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';
import 'package:sana/features/azkar/presentation/widgets/common/count_adjust_control.dart';
import 'package:sana/features/azkar/presentation/widgets/common/counter_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_action_chip.dart';

/// Page 2 illustration: pixel-accurate Tasbeeh item card (copy, edit, delete)
/// paired with the real CounterRing & CountAdjustControl below while a touch
/// indicator taps the counter and increments the count.
class TasbeehCounterIllustration extends StatefulWidget {
  const TasbeehCounterIllustration({super.key});

  @override
  State<TasbeehCounterIllustration> createState() =>
      _TasbeehCounterIllustrationState();
}

class _TasbeehCounterIllustrationState extends State<TasbeehCounterIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms1600 * 2,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion) {
      _controller.value = 0.85;
    } else {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final color = context.color;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: AppSize.w260 + AppSize.w40,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = reduceMotion ? 0.85 : _controller.value;

              // Three taps at t = 0.22, 0.45, 0.68 -> count goes 0 -> 1 -> 2 -> 3.
              final count = t < 0.24
                  ? 0
                  : t < 0.47
                  ? 1
                  : t < 0.70
                  ? 2
                  : 3;

              var touchPress = 0.0;
              var touchOpacity = 0.0;
              if (!reduceMotion && t >= 0.12 && t < 0.80) {
                touchOpacity = t < 0.18
                    ? (t - 0.12) / 0.06
                    : t > 0.74
                    ? (0.80 - t) / 0.06
                    : 1.0;
                for (final tapCenter in const [0.23, 0.46, 0.69]) {
                  final dist = (t - tapCenter).abs();
                  if (dist < 0.06) {
                    touchPress = AppCurves.easeInOut.transform(
                      1 - (dist / 0.06),
                    );
                  }
                }
              }

              return IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Upper card matching ReadingItemCard + TasbeehItemCard actions
                    AppSectionCard(
                      padding: EdgeInsets.all(AppSize.p12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const ZikrActionChip(
                                icon: AppIcons.copy,
                                label: AppStrings.copy,
                                onPressed: _noop,
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    AppIcons.edit,
                                    size: AppSize.icon20,
                                    color: color.iconNeutral,
                                  ),
                                  AppGap.w(AppSize.p12),
                                  Icon(
                                    AppIcons.delete,
                                    size: AppSize.icon20,
                                    color: color.iconNeutral,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          AppGap.h(AppSize.p16),
                          Text(
                            AppStrings.azkarHelpSampleTasbeeh,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.fontReadingW700Primary(
                              context,
                              AppSize.f16,
                            ),
                          ),
                          AppGap.h(AppSize.p12),
                        ],
                      ),
                    ),
                    AppGap.h(AppSize.p8),

                    // Bottom bar matching TasbeehItemCard
                    Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.tapToCount,
                            maxLines: AppConstants.maxOneLine,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.font12W500Secondary(context),
                          ),
                        ),
                        AppGap.w(AppSize.p8),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              AppSize.circularRadius,
                            ),
                            border: Border.all(
                              color: color.dividerColor,
                              width: AppSize.borderWidth,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSize.p8,
                            vertical: AppSize.p4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  CounterRing(
                                    currentCount: count,
                                    targetCount: tasbeehDotCount,
                                  ),
                                  if (touchOpacity > 0)
                                    Opacity(
                                      opacity: touchOpacity.clamp(0.0, 1.0),
                                      child: AzkarHelpTouchIndicator(
                                        pressProgress: touchPress,
                                      ),
                                    ),
                                ],
                              ),
                              AppGap.w(AppSize.p4),
                              Directionality(
                                textDirection: TextDirection.ltr,
                                child: CountAdjustControl(
                                  canAdjust: count > 0,
                                  onDecrement: _noop,
                                  onReset: _noop,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

void _noop() {}
