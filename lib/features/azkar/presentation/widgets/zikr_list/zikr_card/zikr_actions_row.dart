import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/azkar/presentation/widgets/common/count_adjust_control.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_counter.dart';

class ZikrActionsRow extends StatelessWidget {
  const ZikrActionsRow({
    required this.progress,
    super.key,
    this.zikrText,
    this.onCountTap,
    this.onCountLongPress,
    this.onDecrement,
    this.onReset,
  });

  final ZikrProgress progress;
  final String? zikrText;
  final VoidCallback? onCountTap;
  final VoidCallback? onCountLongPress;
  final VoidCallback? onDecrement;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final isCompleted = progress.isCompleted;
    final remainingCount = progress.remaining;
    final canReset = progress.canReset;
    final radius = BorderRadius.circular(AppSize.circularRadius);

    return Row(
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
            borderRadius: radius,
            border: Border.all(
              color: context.color.dividerColor,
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
              Semantics(
                value: isCompleted
                    ? AppStrings.completed
                    : AppStrings.remainingCountOfTotal(
                        remainingCount,
                        progress.totalCount,
                      ),
                child: AppPressable(
                  semanticLabel: zikrText == null
                      ? AppStrings.remainingCounterLabel
                      : AppStrings.zikrLabel(zikrText!),
                  onPressed: isCompleted ? null : onCountTap,
                  onLongPress: isCompleted ? null : onCountLongPress,
                  child: ZikrCounter(
                    completedCount: progress.completedCount,
                    totalCount: progress.totalCount,
                  ),
                ),
              ),
              AppGap.w(AppSize.p4),
              Directionality(
                textDirection: TextDirection.ltr,
                child: CountAdjustControl(
                  canAdjust: canReset,
                  onDecrement: () => onDecrement?.call(),
                  onReset: () => onReset?.call(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
