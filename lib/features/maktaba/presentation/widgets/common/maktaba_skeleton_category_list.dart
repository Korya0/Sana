import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

class MaktabaSkeletonCategoryList extends StatelessWidget {
  const MaktabaSkeletonCategoryList({super.key});

  @override
  Widget build(BuildContext context) => AppSliverList(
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
          maktabaSkeletonBlock(
            width: AppSize.w40,
            height: AppSize.w40,
            radius: AppSize.r12,
          ),
          AppGap.w(AppSize.p12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                maktabaSkeletonLine(width: 110, height: 14),
                AppGap.h(AppSize.p2),
                maktabaSkeletonLine(width: 72, height: 10),
              ],
            ),
          ),
          maktabaSkeletonBlock(
            width: AppSize.icon20,
            height: AppSize.icon20,
            radius: AppSize.r4,
          ),
        ],
      ),
    ),
  );
}
