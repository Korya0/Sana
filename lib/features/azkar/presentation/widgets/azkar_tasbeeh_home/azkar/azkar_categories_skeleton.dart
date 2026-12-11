import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_action_toolbar_container.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';
import 'package:sana/features/azkar/data/constants/azkar_constants.dart';
import 'package:skeletonizer/skeletonizer.dart';

class AzkarCategoriesSkeleton extends StatelessWidget {
  const AzkarCategoriesSkeleton({super.key, this.scrollable = false});

  final bool scrollable;

  static double _labelBoxHeight(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(AppSize.f12) *
      AppConstants.azkarCategoryLabelLineHeight *
      AppConstants.maxTwoLines;

  static double _cellHeight(BuildContext context) =>
      AppSize.p6 * AppConstants.boxBorderSides +
      AppSize.icon24 +
      AppSize.p4 +
      _labelBoxHeight(context);

  static int get _rowCount =>
      (azkarCategorySkeletonCount / azkarCategoriesColumnCount).ceil();

  @override
  Widget build(BuildContext context) => Skeletonizer(
    child: IgnorePointer(
      child: AppActionToolbarContainer(
        child: scrollable
            ? SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _rows(context),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: _rows(context),
              ),
      ),
    ),
  );

  List<Widget> _rows(BuildContext context) {
    final rows = <Widget>[];
    for (var row = 0; row < _rowCount; row++) {
      final cells = <Widget>[];
      for (var column = 0; column < azkarCategoriesColumnCount; column++) {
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
          height: _cellHeight(context),
          child: Row(children: cells),
        ),
      );
    }
    return rows;
  }
}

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
              borderRadius: BorderRadius.circular(AppSize.r6),
            ),
          ),
        ),
        AppGap.h(AppSize.p4),
        SizedBox(
          height: AzkarCategoriesSkeleton._labelBoxHeight(context),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FractionallySizedBox(
                widthFactor: azkarSkeletonBarWidthPrimary,
                child: Bone(
                  width: double.infinity,
                  height: AppSize.h10,
                  uniRadius: AppSize.r5,
                ),
              ),
              AppGap.h(AppSize.p4),
              FractionallySizedBox(
                widthFactor: azkarSkeletonBarWidthSecondary,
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
