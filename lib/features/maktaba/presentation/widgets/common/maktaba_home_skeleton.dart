import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_category_list.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_hero_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_my_books_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

// Home: hero card, «كتبي» card, section title and category tiles
class MaktabaHomeSkeleton extends StatelessWidget {
  const MaktabaHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) => MaktabaSkeletonSliver(
    child: SliverMainAxisGroup(
      slivers: [
        const MaktabaSkeletonHeroCard(),
        const MaktabaSkeletonMyBooksCard(),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSize.p16,
            right: AppSize.p16,
            top: AppSize.p16,
          ),
          sliver: SliverToBoxAdapter(
            child: maktabaSkeletonLine(width: 96, height: 14),
          ),
        ),
        const MaktabaSkeletonCategoryList(),
        SliverToBoxAdapter(child: AppGap.h(AppSize.sbp)),
      ],
    ),
  );
}
