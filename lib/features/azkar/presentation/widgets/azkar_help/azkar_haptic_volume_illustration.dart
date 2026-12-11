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
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';
import 'package:sana/features/azkar/presentation/widgets/common/counter_ring.dart';

/// Combined illustration showing the Azkar options bottom sheet enabling both
/// haptic feedback ("اهتزاز العداد") and volume-button counting
/// ("العد بأزرار الصوت"), followed by the phone emulator vibrating while
/// side volume button presses increment the mini Tasbeeh card counter.
class AzkarHapticVolumeIllustration extends StatefulWidget {
  const AzkarHapticVolumeIllustration({super.key});

  @override
  State<AzkarHapticVolumeIllustration> createState() =>
      _AzkarHapticVolumeIllustrationState();
}

class _AzkarHapticVolumeIllustrationState
    extends State<AzkarHapticVolumeIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.ms1600 * 3,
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

  double _pulse(double t, double start, double end) {
    if (t < start || t >= end) return 0;
    final mid = (start + end) / 2;
    final half = (end - start) / 2;
    return AppCurves.easeInOut.transform(1 - ((t - mid).abs() / half));
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final color = context.color;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSize.p12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = reduceMotion ? 0.85 : _controller.value;

            // Phase 1 (0.08..0.24): tap row 0 -> enable haptic feedback.
            // Phase 2 (0.24..0.40): tap row 1 -> enable volume counting.
            final hapticOn = reduceMotion || t >= 0.16;
            final volumeOn = reduceMotion || t >= 0.32;

            final int? highlightedRow = reduceMotion
                ? null
                : (t >= 0.08 && t < 0.24)
                ? 0
                : (t >= 0.24 && t < 0.40)
                ? 1
                : null;

            final double touchPress = highlightedRow == 0
                ? _pulse(t, 0.10, 0.22)
                : highlightedRow == 1
                ? _pulse(t, 0.26, 0.38)
                : 0.0;
            final double touchOpacity = highlightedRow != null ? 1.0 : 0.0;

            // Phase 3 (0.44..0.94): 3 volume-button presses -> count 0..3
            // with simultaneous phone vibration on each press.
            final count = !volumeOn
                ? 0
                : t < 0.48
                ? 0
                : t < 0.64
                ? 1
                : t < 0.80
                ? 2
                : 3;

            var volumePressProgress = 0.0;
            if (!reduceMotion && volumeOn) {
              for (final center in const [0.47, 0.63, 0.79]) {
                final p = _pulse(t, center - 0.05, center + 0.05);
                if (p > volumePressProgress) volumePressProgress = p;
              }
            }
            final isVibrating =
                !reduceMotion && hapticOn && volumePressProgress > 0.1;

            return Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AzkarHelpOptionsSheetPreview(
                  hapticEnabled: hapticOn,
                  volumeEnabled: volumeOn,
                  highlightedRow: highlightedRow,
                  touchOpacity: touchOpacity,
                  touchPress: touchPress,
                ),
                AppGap.w(AppSize.p12),
                AzkarHelpPhoneEmulator(
                  showVolumeButtons: true,
                  volumePressProgress: volumePressProgress,
                  isVibrating: isVibrating,
                  vibrationPhase: t,
                  screenChild: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(AppSize.p6),
                        decoration: BoxDecoration(
                          color: color.secondaryScaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(AppSize.r8),
                          border: Border.all(
                            color: color.dividerColor,
                            width: AppSize.borderWidth,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  AppIcons.copy,
                                  size: AppSize.icon10,
                                  color: color.iconNeutral,
                                ),
                                Icon(
                                  AppIcons.vibration,
                                  size: AppSize.icon10,
                                  color: hapticOn
                                      ? color.primary
                                      : color.iconNeutral,
                                ),
                              ],
                            ),
                            AppGap.h(AppSize.p6),
                            Text(
                              AppStrings.tasbeehPresetSubhanAllah,
                              maxLines: AppConstants.maxOneLine,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.font11W700Primary(context),
                            ),
                          ],
                        ),
                      ),
                      AppGap.h(AppSize.p6),
                      CounterRing(
                        currentCount: count,
                        targetCount: tasbeehDotCount,
                        dimension: AppSize.w40,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
