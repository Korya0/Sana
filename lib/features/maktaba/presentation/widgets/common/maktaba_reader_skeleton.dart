import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Reader: current section card followed by passage cards
class MaktabaReaderSkeleton extends StatelessWidget {
  const MaktabaReaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) => MaktabaSkeletonSliver(
    child: SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(
            child: AppSectionCard(
              padding: EdgeInsets.all(AppSize.p12),
              child: Row(
                children: [
                  maktabaSkeletonBlock(
                    width: AppSize.icon20,
                    height: AppSize.icon20,
                    radius: AppSize.r4,
                  ),
                  AppGap.w(AppSize.p8),
                  Expanded(child: maktabaSkeletonLine(width: 140, height: 14)),
                ],
              ),
            ),
          ),
        ),
        AppSliverList(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          itemCount: AppConstants.maktabaSkeletonPassageCount,
          separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
          itemBuilder: (context, index) => AppSectionCard(
            padding: EdgeInsets.all(AppSize.p12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                maktabaSkeletonLine(width: 80, height: 10),
                AppGap.h(AppSize.p12),
                const Bone.multiText(lines: AppConstants.maktabaSkeletonLines),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}
