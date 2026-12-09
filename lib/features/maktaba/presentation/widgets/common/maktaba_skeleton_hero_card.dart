import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

class MaktabaSkeletonHeroCard extends StatelessWidget {
  const MaktabaSkeletonHeroCard({super.key});

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsets.only(
      left: AppSize.p16,
      right: AppSize.p16,
      top: AppSize.p8,
    ),
    sliver: SliverToBoxAdapter(
      child: AppSectionCard(
        child: Row(
          children: [
            maktabaSkeletonBlock(
              width: AppSize.w52,
              height: AppSize.w52,
              radius: AppSize.r16,
            ),
            AppGap.w(AppSize.p12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  maktabaSkeletonLine(width: 150, height: 18),
                  AppGap.h(AppSize.p6),
                  maktabaSkeletonLine(width: 210, height: 10),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
