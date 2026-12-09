import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

class DhikrRepeatSlotsCard extends StatelessWidget {
  const DhikrRepeatSlotsCard({
    required this.used,
    required this.total,
    super.key,
  });

  final int used;
  final int total;

  @override
  Widget build(BuildContext context) => AppInsetCard(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p12,
      vertical: AppSize.p6,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.dhikrRepeatSlotsTitle,
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font13W700Primary(context),
              ),
              AppGap.h(AppSize.p2),
              Text(
                AppStrings.dhikrRepeatSlotsUsed(used, total),
                maxLines: AppConstants.maxOneLine,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.font12W500Secondary(context),
              ),
            ],
          ),
        ),
        AppGap.w(AppSize.p12),
        DhikrRepeatSlotsRing(used: used, total: total),
      ],
    ),
  );
}

class DhikrRepeatSlotsRing extends StatelessWidget {
  const DhikrRepeatSlotsRing({
    required this.used,
    required this.total,
    super.key,
  });

  final int used;
  final int total;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.shouldReduceMotion;
    final value = total <= 0 ? 0.0 : (used / total).clamp(0.0, 1.0);

    return SizedBox(
      width: AppSize.h40,
      height: AppSize.h40,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: reduceMotion ? Duration.zero : AppDurations.ms400,
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: AppSize.progressStrokeWidth,
                backgroundColor: context.color.trackColor,
                color: context.color.primary,
              ),
            ),
            Text(
              AppStrings.dhikrRepeatSlotsRing(used),
              maxLines: AppConstants.maxOneLine,
              style: AppTextStyles.font12W700Primary(context),
            ),
          ],
        ),
      ),
    );
  }
}
