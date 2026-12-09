import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';

// Gold category icon in a bordered square at the top-end corner
class MaktabaCoverIconBadge extends StatelessWidget {
  const MaktabaCoverIconBadge({
    required this.categoryKey,
    required this.side,
    super.key,
  });

  final String categoryKey;
  final double side;

  @override
  Widget build(BuildContext context) => Container(
    width: side,
    height: side,
    decoration: BoxDecoration(
      color: AppColorsCommon.black.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppSize.r4),
      border: Border.all(
        color: maktabaCoverGold.withValues(alpha: 0.4),
        width: AppSize.borderWidth,
      ),
    ),
    child: Icon(
      maktabaCategoryIcon(categoryKey),
      size: side * 0.58,
      color: maktabaCoverGold,
    ),
  );
}
