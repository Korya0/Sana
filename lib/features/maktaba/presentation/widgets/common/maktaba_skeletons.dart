import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Loading skeletons are built from the real row geometry, so the list does not
/// jump when the books arrive.
class MaktabaHomeCardSkeleton extends StatelessWidget {
  const MaktabaHomeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _MaktabaSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (
          var index = 0;
          index < AppConstants.maktabaSkeletonBookCount;
          index++
        )
          const MaktabaBookRowSkeleton(),
      ],
    ),
  );
}

/// Books screen skeleton: search field, chips and rows.
class MaktabaBooksSkeleton extends StatelessWidget {
  const MaktabaBooksSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _MaktabaSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MaktabaSkeletonBar(height: AppSize.h48),
        AppGap.h(AppSize.p12),
        Row(
          children: [
            for (
              var index = 0;
              index < AppConstants.maktabaSkeletonCategoryCount;
              index++
            ) ...[
              Expanded(child: _MaktabaSkeletonBar(height: AppSize.h40)),
              if (index < AppConstants.maktabaSkeletonCategoryCount - 1)
                AppGap.w(AppSize.p8),
            ],
          ],
        ),
        AppGap.h(AppSize.p16),
        for (
          var index = 0;
          index < AppConstants.maktabaSkeletonBookCount;
          index++
        )
          const MaktabaBookRowSkeleton(),
      ],
    ),
  );
}

/// Bookmarks sheet skeleton: the resume card and two groups.
class MaktabaBookmarksSkeleton extends StatelessWidget {
  const MaktabaBookmarksSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _MaktabaSkeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _MaktabaSkeletonBar(height: AppSize.h64),
        AppGap.h(AppSize.p12),
        for (
          var index = 0;
          index < AppConstants.maktabaSkeletonCategoryCount;
          index++
        ) ...[
          _MaktabaSkeletonBar(height: AppSize.h24),
          AppGap.h(AppSize.p12),
        ],
      ],
    ),
  );
}

/// One book row: cover, two text lines and the trailing control.
class MaktabaBookRowSkeleton extends StatelessWidget {
  const MaktabaBookRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: AppSize.p8),
    child: Row(
      children: [
        Container(
          width: AppSize.w52,
          height: AppSize.h75,
          decoration: BoxDecoration(
            color: context.color.dividerColor,
            borderRadius: BorderRadius.circular(AppSize.r8),
          ),
        ),
        AppGap.w(AppSize.p12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MaktabaSkeletonBar(height: AppSize.h12),
              AppGap.h(AppSize.p8),
              _MaktabaSkeletonBar(height: AppSize.h10),
            ],
          ),
        ),
        AppGap.w(AppSize.p8),
        _MaktabaSkeletonBar(height: AppSize.h12, width: AppSize.w40),
      ],
    ),
  );
}

class _MaktabaSkeletonBar extends StatelessWidget {
  const _MaktabaSkeletonBar({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: context.color.dividerColor,
      borderRadius: BorderRadius.circular(AppSize.r8),
    ),
  );
}

class _MaktabaSkeleton extends StatelessWidget {
  const _MaktabaSkeleton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Skeletonizer(
      effect: context.shouldReduceMotion
          ? SolidColorEffect(color: context.color.dividerColor)
          : null,
      child: child,
    ),
  );
}
