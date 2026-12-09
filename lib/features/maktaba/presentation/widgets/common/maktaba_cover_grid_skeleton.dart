import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

// Category and search results: optional filter, count and three cover columns
class MaktabaCoverGridSkeleton extends StatelessWidget {
  const MaktabaCoverGridSkeleton({super.key, this.showFilter = false});

  final bool showFilter;

  @override
  Widget build(BuildContext context) => MaktabaSkeletonSliver(
    child: SliverMainAxisGroup(
      slivers: [
        if (showFilter)
          SliverPadding(
            padding: EdgeInsets.only(
              left: AppSize.p16,
              right: AppSize.p16,
              top: AppSize.p8,
            ),
            sliver: SliverToBoxAdapter(
              child: maktabaSkeletonBlock(
                height: AppSize.h48,
                radius: AppSize.r12,
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          sliver: SliverToBoxAdapter(
            child: maktabaSkeletonLine(width: 100, height: 10),
          ),
        ),
        AppSliverGrid.count(
          crossAxisCount: 3,
          childAspectRatio: AppConstants.maktabaCoverAspectRatio,
          mainAxisSpacing: AppSize.p8,
          crossAxisSpacing: AppSize.p8,
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          itemCount: AppConstants.maktabaSkeletonCoverCount,
          itemBuilder: (context, index) =>
              maktabaSkeletonBlock(radius: AppSize.r12),
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}
