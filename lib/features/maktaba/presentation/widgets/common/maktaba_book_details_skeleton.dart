import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_info_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

// Book details: cover, title, info rows and the action buttons
class MaktabaBookDetailsSkeleton extends StatelessWidget {
  const MaktabaBookDetailsSkeleton({super.key});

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
            child: Center(
              child: SizedBox(
                width: AppSize.w140,
                child: AspectRatio(
                  aspectRatio: AppConstants.maktabaCoverAspectRatio,
                  child: maktabaSkeletonBlock(radius: AppSize.r12),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p16,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                maktabaSkeletonLine(width: 190, height: 18),
                AppGap.h(AppSize.p8),
                maktabaSkeletonLine(width: 130, height: 12),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p16,
          ),
          sliver: const SliverToBoxAdapter(child: MaktabaSkeletonInfoCard()),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p16,
          ),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: maktabaSkeletonBlock(
                    height: AppSize.h48,
                    radius: AppSize.r12,
                  ),
                ),
                AppGap.w(AppSize.p12),
                Expanded(
                  child: maktabaSkeletonBlock(
                    height: AppSize.h48,
                    radius: AppSize.r12,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}
