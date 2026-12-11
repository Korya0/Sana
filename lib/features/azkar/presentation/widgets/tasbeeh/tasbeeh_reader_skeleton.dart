import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/buttons/app_text_button.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/widgets/common/count_adjust_control.dart';
import 'package:sana/features/azkar/presentation/widgets/common/counter_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/common/reading_item_card.dart';
import 'package:skeletonizer/skeletonizer.dart';

class TasbeehReaderSkeleton extends StatelessWidget {
  const TasbeehReaderSkeleton({required this.fillHeight, super.key});

  final double fillHeight;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: fillHeight,
    child: Padding(
      padding: AppSize.shp.copyWith(top: AppSize.p8),
      child: Center(
        child: AppContentWidth(
          child: IgnorePointer(
            child: Skeletonizer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: AppTextButton(
                          icon: AppIcons.addCircle,
                          label: AppStrings.addTasbeeh,
                          onPressed: _noop,
                        ),
                      ),
                      Flexible(
                        child: AppTextButton(
                          icon: AppIcons.list,
                          label: AppStrings.tasbeehListTitle,
                          onPressed: _noop,
                        ),
                      ),
                    ],
                  ),
                  AppGap.h(AppSize.p8),
                  const AppDivider(),
                  AppGap.h(AppSize.p8),
                  Expanded(
                    child: ReadingItemCard(
                      text: AppStrings.tasbeehPresetSubhanAllah,
                      fontSize: AppSize.f24,
                      onCopyTap: _noop,
                      leadingActions: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIconButton(
                            icon: AppIcons.edit,
                            tooltip: AppStrings.editTasbeeh,
                            onPressed: _noop,
                          ),
                          AppGap.w(AppSize.p4),
                          const AppIconButton(
                            icon: AppIcons.delete,
                            tooltip: AppStrings.deleteTasbeeh,
                            onPressed: _noop,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppGap.h(AppSize.p8),
                  Row(
                    textDirection: TextDirection.ltr,
                    children: [
                      const Expanded(
                        child: Text(
                          AppStrings.tapToCount,
                          maxLines: AppConstants.maxOneLine,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppGap.w(AppSize.p8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppSize.circularRadius,
                          ),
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
                            const AppPressable(
                              onPressed: _noop,
                              child: CounterRing(
                                currentCount: 0,
                                targetCount: tasbeehDotCount,
                              ),
                            ),
                            AppGap.w(AppSize.p4),
                            const Directionality(
                              textDirection: TextDirection.ltr,
                              child: CountAdjustControl(
                                canAdjust: false,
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
            ),
          ),
        ),
      ),
    ),
  );
}

void _noop() {}
