import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeleton_parts.dart';

class MaktabaSkeletonInfoRow extends StatelessWidget {
  const MaktabaSkeletonInfoRow({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      maktabaSkeletonBlock(
        width: AppSize.icon16,
        height: AppSize.icon16,
        radius: AppSize.r4,
      ),
      AppGap.w(AppSize.p8),
      Expanded(child: maktabaSkeletonLine(height: 10)),
    ],
  );
}
