import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/slivers/app_sliver_grid.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Shimmering placeholders shown while a Maktaba screen loads. Every skeleton
// mirrors the real layout, so the switch from loading to content keeps the same
// rhythm instead of jumping from a spinner to a full page.

// Text placeholder with a pill radius
Widget _line({double width = 120, double height = 12}) => Bone(
  width: width,
  height: height,
  uniRadius: height / 2,
);

// Block placeholder such as a cover or an icon
Widget _block({
  double? width,
  double? height,
  double radius = 12,
}) => Bone(
  width: width,
  height: height,
  borderRadius: BorderRadius.circular(radius),
);

// Wraps a sliver tree so only the bones shimmer; the cards keep their real
// surface, border and radius.
class _SkeletonSliver extends StatelessWidget {
  const _SkeletonSliver({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Skeletonizer.sliver(
    ignoreContainers: true,
    child: child,
  );
}

// Home: hero card, «كتبي» card, section title and category tiles
class MaktabaHomeSkeleton extends StatelessWidget {
  const MaktabaHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _SkeletonSliver(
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
              child: Row(
                children: [
                  _block(
                    width: AppSize.w52,
                    height: AppSize.w52,
                    radius: AppSize.r16,
                  ),
                  AppGap.w(AppSize.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _line(width: 150, height: 18),
                        AppGap.h(AppSize.p6),
                        _line(width: 210, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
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
            child: AppSectionCard(
              padding: EdgeInsets.all(AppSize.p12),
              child: Row(
                children: [
                  _block(
                    width: AppSize.w40,
                    height: AppSize.w40,
                    radius: AppSize.r12,
                  ),
                  AppGap.w(AppSize.p12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _line(width: 120, height: 14),
                        AppGap.h(AppSize.p4),
                        _line(width: 170, height: 10),
                      ],
                    ),
                  ),
                  _block(
                    width: AppSize.icon20,
                    height: AppSize.icon20,
                    radius: AppSize.r4,
                  ),
                ],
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
          sliver: SliverToBoxAdapter(child: _line(width: 96, height: 14)),
        ),
        AppSliverList(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          itemCount: AppConstants.maktabaSkeletonCategoryCount,
          separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
          itemBuilder: (context, index) => AppSectionCard(
            padding: EdgeInsets.all(AppSize.p12),
            child: Row(
              children: [
                _block(
                  width: AppSize.w40,
                  height: AppSize.w40,
                  radius: AppSize.r12,
                ),
                AppGap.w(AppSize.p12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(width: 110, height: 14),
                      AppGap.h(AppSize.p2),
                      _line(width: 72, height: 10),
                    ],
                  ),
                ),
                _block(
                  width: AppSize.icon20,
                  height: AppSize.icon20,
                  radius: AppSize.r4,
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

// Category and search results: optional filter, count and three cover columns
class MaktabaCoverGridSkeleton extends StatelessWidget {
  const MaktabaCoverGridSkeleton({super.key, this.showFilter = false});

  final bool showFilter;

  @override
  Widget build(BuildContext context) => _SkeletonSliver(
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
              child: _block(height: AppSize.h48, radius: AppSize.r12),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          sliver: SliverToBoxAdapter(child: _line(width: 100, height: 10)),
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
          itemBuilder: (context, index) => _block(radius: AppSize.r12),
        ),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}

// Book details: cover, title, info rows and the action buttons
class MaktabaBookDetailsSkeleton extends StatelessWidget {
  const MaktabaBookDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _SkeletonSliver(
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
                  child: _block(radius: AppSize.r12),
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
                _line(width: 190, height: 18),
                AppGap.h(AppSize.p8),
                _line(width: 130, height: 12),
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
          sliver: SliverToBoxAdapter(
            child: AppSectionCard(
              child: Column(
                children: [
                  _infoRow(),
                  AppGap.h(AppSize.p12),
                  _infoRow(),
                  AppGap.h(AppSize.p12),
                  _infoRow(),
                ],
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
            child: Row(
              children: [
                Expanded(
                  child: _block(height: AppSize.h48, radius: AppSize.r12),
                ),
                AppGap.w(AppSize.p12),
                Expanded(
                  child: _block(height: AppSize.h48, radius: AppSize.r12),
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

Widget _infoRow() => Row(
  children: [
    _block(width: AppSize.icon16, height: AppSize.icon16, radius: AppSize.r4),
    AppGap.w(AppSize.p8),
    Expanded(child: _line(height: 10)),
  ],
);

// Reader: current section card followed by passage cards
class MaktabaReaderSkeleton extends StatelessWidget {
  const MaktabaReaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _SkeletonSliver(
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
                  _block(
                    width: AppSize.icon20,
                    height: AppSize.icon20,
                    radius: AppSize.r4,
                  ),
                  AppGap.w(AppSize.p8),
                  Expanded(child: _line(width: 140, height: 14)),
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
                _line(width: 80, height: 10),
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

// Tafsir: ayah cards with the Quran text and its explanation
class MaktabaTafsirSkeleton extends StatelessWidget {
  const MaktabaTafsirSkeleton({super.key});

  @override
  Widget build(BuildContext context) => _SkeletonSliver(
    child: SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p8,
          ),
          sliver: SliverToBoxAdapter(child: _line(width: 120, height: 12)),
        ),
        AppSliverList(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p12,
          ),
          itemCount: AppConstants.maktabaSkeletonPassageCount,
          separatorBuilder: (_, _) => AppGap.h(AppSize.p8),
          itemBuilder: (context, index) => AppSectionCard(
            padding: EdgeInsets.all(AppSize.p12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(width: 72, height: 10),
                AppGap.h(AppSize.p8),
                const Bone.multiText(lines: AppConstants.maktabaSkeletonLines),
                AppGap.h(AppSize.p12),
                Row(
                  children: [
                    _block(
                      width: AppSize.icon16,
                      height: AppSize.icon16,
                      radius: AppSize.r4,
                    ),
                    AppGap.w(AppSize.p4),
                    _line(width: 64, height: 10),
                  ],
                ),
                AppGap.h(AppSize.p8),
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
