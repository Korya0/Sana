import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/azkar/data/constants/azkar_constants.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/domain/entities/azkar_tasbeeh_settings_entity.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ZikrListSkeleton extends StatelessWidget {
  const ZikrListSkeleton({super.key});

  static const ZikrEntity _dummyZikr = ZikrEntity(
    id: 1,
    text: AppStrings.loading,
    description: AppStrings.loading,
    count: skeletonZikrRepetitions,
  );

  static const ZikrProgress _dummyProgress = ZikrProgress(
    completedCount: 0,
    totalCount: skeletonZikrRepetitions,
    remaining: skeletonZikrRepetitions,
    isCompleted: false,
    canReset: false,
  );

  @override
  Widget build(BuildContext context) => Skeletonizer.sliver(
    child: SliverFillRemaining(
      hasScrollBody: false,
      child: IgnorePointer(
        child: Padding(
          padding: AppSize.shp.copyWith(top: AppSize.p8),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(
                    width: AppSize.w48,
                    height: AppSize.h48,
                    child: Icon(
                      AppIcons.back,
                      size: AppSize.icon20,
                    ),
                  ),
                  AppGap.w(AppSize.p4),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppStrings.loading,
                          style: AppTextStyles.font12W500Secondary(context),
                        ),
                        AppGap.h(AppSize.p4),
                        Row(
                          children: [
                            for (
                              var index = 0;
                              index < tasbeehDotCount;
                              index++
                            )
                              Expanded(
                                child: Center(
                                  child: SizedBox.square(
                                    dimension: AppSize.p6,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: context.color.trackColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppGap.w(AppSize.p4),
                  SizedBox(
                    width: AppSize.w48,
                    height: AppSize.h48,
                    child: Icon(
                      AppIcons.arrowForward,
                      size: AppSize.icon20,
                    ),
                  ),
                ],
              ),
              AppGap.h(AppSize.p12),
              const Expanded(
                child: ZikrItemCardContent(
                  zikr: _dummyZikr,
                  progress: _dummyProgress,
                  fontSize: AzkarTasbeehSettingsEntity.defaultFontSize,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
