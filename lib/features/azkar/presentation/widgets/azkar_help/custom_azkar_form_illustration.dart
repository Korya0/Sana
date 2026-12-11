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
import 'package:sana/core/widgets/app_section_card.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';

/// Page showing the custom azkar form: entering the section name, tapping
/// "إضافة ذكر" to fill and save a zikr, and seeing it appear in the list.
class CustomAzkarFormIllustration extends StatefulWidget {
  const CustomAzkarFormIllustration({super.key});

  @override
  State<CustomAzkarFormIllustration> createState() =>
      _CustomAzkarFormIllustrationState();
}

class _CustomAzkarFormIllustrationState
    extends State<CustomAzkarFormIllustration>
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
      _controller.value = 0.90;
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
        child: SizedBox(
          width: AppSize.w260 + AppSize.w24,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = reduceMotion ? 0.90 : _controller.value;

              // 0.00..0.25: Type section name.
              // 0.25..0.38: Tap "إضافة ذكر".
              // 0.38..0.78: ZikrFormView mini sheet types zikr + saves.
              // 0.78..1.00: Form shows section name + newly added zikr card.
              const fullCategory = AppStrings.azkarHelpSampleCategoryName;
              final catProgress = reduceMotion
                  ? 1.0
                  : (t / 0.24).clamp(0.0, 1.0);
              final typedCategory = fullCategory.substring(
                0,
                (fullCategory.length * catProgress).round(),
              );

              final tapAddPress = _pulse(t, 0.25, 0.37);
              final showZikrSheet = !reduceMotion && t >= 0.38 && t < 0.78;
              final showAddedItem = reduceMotion || t >= 0.78;

              const fullZikr = AppStrings.azkarHelpSampleZikrOne;
              final zikrProgress = ((t - 0.42) / 0.22).clamp(0.0, 1.0);
              final typedZikr = fullZikr.substring(
                0,
                (fullZikr.length * zikrProgress).round(),
              );
              final tapSavePress = _pulse(t, 0.66, 0.76);

              return Container(
                padding: EdgeInsets.all(AppSize.p12),
                decoration: BoxDecoration(
                  color: color.secondaryScaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(AppSize.r16),
                  border: Border.all(
                    color: color.dividerColor,
                    width: AppSize.borderWidth,
                  ),
                ),
                child: showZikrSheet
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppStrings.addZikr,
                                style: AppTextStyles.font13W700Primary(context),
                              ),
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  Text(
                                    AppStrings.save,
                                    style: AppTextStyles.font12W700Brand(
                                      context,
                                    ),
                                  ),
                                  if (tapSavePress > 0)
                                    AzkarHelpTouchIndicator(
                                      pressProgress: tapSavePress,
                                    ),
                                ],
                              ),
                            ],
                          ),
                          AppGap.h(AppSize.p8),
                          const AppDivider(),
                          AppGap.h(AppSize.p8),
                          _MiniField(
                            label: AppStrings.zikrText,
                            value: typedZikr,
                            hint: AppStrings.zikrTextHint,
                          ),
                          AppGap.h(AppSize.p6),
                          const _MiniField(
                            label: AppStrings.targetCount,
                            value: AppStrings.azkarHelpSampleTarget,
                            hint: AppStrings.targetCountHint,
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.center,
                                children: [
                                  const IgnorePointer(
                                    child: AppTextButton(
                                      icon: AppIcons.addCircle,
                                      label: AppStrings.addZikr,
                                      onPressed: _noop,
                                    ),
                                  ),
                                  if (tapAddPress > 0)
                                    AzkarHelpTouchIndicator(
                                      pressProgress: tapAddPress,
                                    ),
                                ],
                              ),
                              Icon(
                                AppIcons.info,
                                size: AppSize.icon16,
                                color: color.iconSecondary,
                              ),
                            ],
                          ),
                          const AppDivider(),
                          AppGap.h(AppSize.p8),
                          _MiniField(
                            label: AppStrings.azkarName,
                            value: typedCategory,
                            hint: AppStrings.azkarNameHint,
                          ),
                          if (showAddedItem) ...[
                            AppGap.h(AppSize.p8),
                            AppSectionCard(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSize.p12,
                                vertical: AppSize.p8,
                              ),
                              child: Text(
                                AppStrings.azkarHelpSampleZikrOne,
                                maxLines: AppConstants.maxOneLine,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.font12W700Primary(context),
                              ),
                            ),
                          ],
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

class _MiniField extends StatelessWidget {
  const _MiniField({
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
