import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/cards/app_section_card.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_info_row.dart';

class MaktabaSkeletonInfoCard extends StatelessWidget {
  const MaktabaSkeletonInfoCard({super.key});

  @override
  Widget build(BuildContext context) => AppSectionCard(
    child: Column(
      children: [
        const MaktabaSkeletonInfoRow(),
        AppGap.h(AppSize.p12),
        const MaktabaSkeletonInfoRow(),
        AppGap.h(AppSize.p12),
        const MaktabaSkeletonInfoRow(),
      ],
    ),
  );
}
