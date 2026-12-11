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
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_help/azkar_help_preview_widgets.dart';

/// Page showing how to open "إدارة الأذكار" from the 3-dots menu next to
/// "الأذكار" and tap "إنشاء أذكار" on the empty custom azkar screen.
class CustomAzkarOpenIllustration extends StatefulWidget {
  const CustomAzkarOpenIllustration({super.key});

  @override
  State<CustomAzkarOpenIllustration> createState() =>
      _CustomAzkarOpenIllustrationState();
}

class _CustomAzkarOpenIllustrationState
    extends State<CustomAzkarOpenIllustration>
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
        child: SizedBox(
          width: AppSize.w260 + AppSize.w24,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = reduceMotion ? 0.85 : _controller.value;

              // Phase 1 (0.0..0.20): Home header, tap 3-dots icon.
              // Phase 2 (0.20..0.52): Options sheet open, tap "إدارة الأذكار".
              // Phase 3 (0.52..1.00): Empty CustomAzkarListView, tap "إنشاء أذكار".
              final showSheet = !reduceMotion && t >= 0.18 && t < 0.54;
              final showEmptyScreen = reduceMotion || t >= 0.54;

              final tapMorePress = _pulse(t, 0.08, 0.18);
              final tapManagePress = _pulse(t, 0.34, 0.48);
              final tapCreatePress = _pulse(t, 0.72, 0.88);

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
                child: showEmptyScreen
                    ? Stack(
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                AppIcons.azkar,
                                size: AppSize.icon32,
                                color: color.iconBrand,
                              ),
                              AppGap.h(AppSize.p8),
                              Text(
                                AppStrings.noCustomAzkarYet,
                                style: AppTextStyles.font13W700Primary(context),
                              ),
                              AppGap.h(AppSize.p12),
                              const IgnorePointer(
                                child: AppButton(
                                  label: AppStrings.addCustomAzkar,
                                  isCompact: true,
                                  onPressed: _noop,
                                ),
                              ),
                            ],
                          ),
                          if (!reduceMotion && tapCreatePress > 0)
                            Positioned(
                              bottom: 0,
                              child: AzkarHelpTouchIndicator(
                                pressProgress: tapCreatePress,
                              ),
                            ),
                        ],
                      )
                    : Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppStrings.azkarTitle,
                                    style: AppTextStyles.font14W700Primary(
                                      context,
                                    ),
                                  ),
                                  Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      Icon(
                                        AppIcons.more,
                                        size: AppSize.icon20,
                                        color: color.iconNeutral,
                                      ),
                                      if (tapMorePress > 0)
                                        AzkarHelpTouchIndicator(
                                          pressProgress: tapMorePress,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              AppGap.h(AppSize.p8),
                              if (showSheet) ...[
                                const AppDivider(),
                                AppGap.h(AppSize.p8),
                                Stack(
                                  clipBehavior: Clip.none,
                                  alignment: AlignmentDirectional.centerEnd,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppSize.p8,
                                        vertical: AppSize.p8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tapManagePress > 0.1
                                            ? color.primary.withValues(
                                                alpha:
                                                    AppConstants.opacityGhost,
                                              )
                                            : color.scaffoldBackgroundColor,
                                        borderRadius: BorderRadius.circular(
                                          AppSize.r8,
                                        ),
                                        border: Border.all(
                                          color: color.dividerColor,
                                          width: AppSize.borderWidth,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            AppIcons.azkar,
                                            size: AppSize.icon16,
                                            color: color.iconBrand,
                                          ),
                                          AppGap.w(AppSize.p8),
                                          Text(
                                            AppStrings.manageCustomAzkar,
                                            style:
                                                AppTextStyles.font12W700Primary(
                                                  context,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (tapManagePress > 0)
                                      PositionedDirectional(
                                        end: AppSize.p12,
                                        child: AzkarHelpTouchIndicator(
                                          pressProgress: tapManagePress,
                                        ),
                                      ),
                                  ],
                                ),
                              ] else
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AppSize.p20,
                                  ),
                                  child: Text(
                                    AppStrings.azkarOptions,
                                    style: AppTextStyles.font12W500Secondary(
                                      context,
                                    ),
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
