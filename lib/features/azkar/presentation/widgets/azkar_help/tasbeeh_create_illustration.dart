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
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_card.dart';

/// Page 1 illustration: shows the exact initial TasbeehCard, taps "إنشاء سبحة",
/// then opens the Tasbeeh form bottom sheet and fills sample text and count.
class TasbeehCreateIllustration extends StatefulWidget {
  const TasbeehCreateIllustration({super.key});

  @override
  State<TasbeehCreateIllustration> createState() =>
      _TasbeehCreateIllustrationState();
}

class _TasbeehCreateIllustrationState extends State<TasbeehCreateIllustration>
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

              // Touch pulse on "إنشاء سبحة" from t = 0.16..0.34.
              final showTouch = t >= 0.14 && t < 0.36;
              final touchOpacity = !showTouch
                  ? 0.0
                  : t < 0.20
                  ? (t - 0.14) / 0.06
                  : t > 0.30
                  ? (0.36 - t) / 0.06
                  : 1.0;
              final touchPress = t >= 0.22 && t < 0.32
                  ? AppCurves.easeInOut.transform(
                      1 - ((t - 0.27).abs() / 0.05).clamp(0.0, 1.0),
                    )
                  : 0.0;

              // Bottom sheet slides in at t = 0.36..0.46 and stays until 0.96.
              final sheetProgress = t < 0.36
                  ? 0.0
                  : t < 0.46
                  ? AppCurves.easeOutCubic.transform((t - 0.36) / 0.10)
                  : t > 0.94
                  ? AppCurves.easeInCubic.transform((1.0 - t) / 0.06)
                  : 1.0;

              // Text typing from t = 0.48..0.70; target count typing from 0.70..0.82.
              final textProgress = ((t - 0.48) / 0.22).clamp(0.0, 1.0);
              final countProgress = ((t - 0.70) / 0.12).clamp(0.0, 1.0);
              const fullText = AppStrings.azkarHelpSampleTasbeeh;
              const fullCount = AppStrings.azkarHelpSampleTarget;
              final typedText = fullText.substring(
                0,
                (fullText.length * textProgress).round(),
              );
              final typedCount = fullCount.substring(
                0,
                (fullCount.length * countProgress).round(),
              );

              return Stack(
                alignment: Alignment.center,
                children: [
                  const IgnorePointer(
                    child: TasbeehCard(
                      presets: TasbeehCard.initialPresets,
                      onCreateTasbeeh: _noop,
                      onChangeTasbeeh: _noop,
                      onPresetSelected: _noopSelected,
                      onCount: _noop,
                    ),
                  ),
                  if (showTouch)
                    PositionedDirectional(
                      top: AppSize.p6,
                      end: AppSize.p16,
                      child: Opacity(
                        opacity: touchOpacity.clamp(0.0, 1.0),
                        child: AzkarHelpTouchIndicator(
                          pressProgress: touchPress,
                        ),
                      ),
                    ),
                  if (sheetProgress > 0.01)
                    Transform.translate(
                      offset: Offset(0, (1 - sheetProgress) * AppSize.p48),
                      child: Opacity(
                        opacity: sheetProgress.clamp(0.0, 1.0),
                        child: _TasbeehFormSheetPreview(
                          tasbeehText: typedText,
                          targetText: typedCount,
                          canSave:
                              typedText.length >= AppConstants.minTextLength,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TasbeehFormSheetPreview extends StatelessWidget {
  const _TasbeehFormSheetPreview({
    required this.tasbeehText,
    required this.targetText,
    required this.canSave,
  });

  final String tasbeehText;
  final String targetText;
  final bool canSave;

  @override
  Widget build(BuildContext context) {
    final color = context.color;

    return Container(
      decoration: BoxDecoration(
        color: color.secondaryScaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSize.r16),
        border: Border.all(
          color: color.dividerColor,
          width: AppSize.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: color.dividerColor,
            blurRadius: AppSize.r12,
            offset: Offset(0, AppSize.p4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header matching AppFormSheet + AppSheetHeader
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSize.p12,
              vertical: AppSize.p8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.addTasbeeh,
                    maxLines: AppConstants.maxOneLine,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.font13W700Primary(context),
                  ),
                ),
                Icon(
                  AppIcons.checkCircle,
                  size: AppSize.icon20,
                  color: canSave ? color.primary : color.iconDisabled,
                ),
                AppGap.w(AppSize.p8),
                Icon(
                  AppIcons.close,
                  size: AppSize.icon16,
                  color: color.iconNeutral,
                ),
              ],
            ),
          ),
          const AppDivider(),
          Padding(
            padding: EdgeInsets.all(AppSize.p12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MiniFormField(
                  label: '${AppStrings.tasbeehName} *',
                  value: tasbeehText,
                  hint: AppStrings.tasbeehNameHint,
                ),
                AppGap.h(AppSize.p8),
                _MiniFormField(
                  label: AppStrings.targetCount,
                  value: targetText,
                  hint: AppStrings.tasbeehTargetHint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniFormField extends StatelessWidget {
  const _MiniFormField({
    required this.label,
    required this.value,
    required this.hint,
  });

  final String label;
  final String value;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final hasValue = value.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: AppConstants.maxOneLine,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.font11W700Primary(context),
        ),
        AppGap.h(AppSize.p4),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSize.p8,
            vertical: AppSize.p6,
          ),
          decoration: BoxDecoration(
            color: color.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(AppSize.r8),
            border: Border.all(
              color: hasValue ? color.primary : color.dividerColor,
              width: AppSize.borderWidth,
            ),
          ),
          child: Text(
            hasValue ? value : hint,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: hasValue
                ? AppTextStyles.font12W700Primary(context)
                : AppTextStyles.font12W500Secondary(context),
          ),
        ),
      ],
    );
  }
}

void _noop() {}

void _noopSelected(String _) {}
