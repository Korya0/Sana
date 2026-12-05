import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Loading state of the azkar categories: the approved grid container with
/// placeholder cells, one icon bone over two label bars.
class AzkarCategoriesSkeleton extends StatelessWidget {
  const AzkarCategoriesSkeleton({super.key, this.scrollable = false});

  final bool scrollable;

  static double get _labelBoxHeight =>
      AppSize.f12 *
      AppConstants.azkarCategoryLabelLineHeight *
      AppConstants.maxTwoLines;

  static double get _cellHeight =>
      AppSize.p6 * AppConstants.boxBorderSides +
      AppSize.icon24 +
      AppSize.p4 +
      _labelBoxHeight;

  static int get _rowCount =>
      (AppConstants.azkarCategorySkeletonCount /
              AppConstants.azkarCategoriesColumnCount)
          .ceil();

  @override
  Widget build(BuildContext context) => Skeletonizer(
    child: IgnorePointer(
      child: AppActionToolbarContainer(
        child: scrollable
            ? SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _rows(),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: _rows(),
              ),
      ),
    ),
  );

  List<Widget> _rows() {
    final rows = <Widget>[];
    for (var row = 0; row < _rowCount; row++) {
      final cells = <Widget>[];
      for (
        var column = 0;
        column < AppConstants.azkarCategoriesColumnCount;
        column++
      ) {
        if (column > 0) {
          cells.add(
            const AppActionToolbarDivider(direction: Axis.horizontal),
          );
        }
        cells.add(const Expanded(child: _SkeletonCell()));
      }
      if (row > 0) {
        rows.add(const AppActionToolbarDivider(direction: Axis.vertical));
      }
      rows.add(
        SizedBox(
          height: _cellHeight,
          child: Row(children: cells),
        ),
      );
    }
    return rows;
  }
}

/// One placeholder cell: the bones of the real cell, in the same boxes.
class _SkeletonCell extends StatelessWidget {
  const _SkeletonCell();

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppSize.p4,
      vertical: AppSize.p6,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSize.icon24,
          child: Center(
            child: Bone.square(
              size: AppSize.icon24,
              borderRadius: BorderRadius.circular(AppSize.p6),
            ),
          ),
        ),
        AppGap.h(AppSize.p4),
        SizedBox(
          height: AzkarCategoriesSkeleton._labelBoxHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FractionallySizedBox(
                widthFactor: AppConstants.azkarSkeletonBarWidthPrimary,
                child: Bone(
                  width: double.infinity,
                  height: AppSize.h10,
                  uniRadius: AppSize.r5,
                ),
              ),
              AppGap.h(AppSize.p4),
              FractionallySizedBox(
                widthFactor: AppConstants.azkarSkeletonBarWidthSecondary,
                child: Bone(
                  width: double.infinity,
                  height: AppSize.h10,
                  uniRadius: AppSize.r5,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
