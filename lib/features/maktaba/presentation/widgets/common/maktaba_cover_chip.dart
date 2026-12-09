import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';

// Rounded category label at the top-start corner of the cover
class MaktabaCoverChip extends StatelessWidget {
  const MaktabaCoverChip({
    required this.title,
    required this.fontSize,
    required this.width,
    super.key,
  });

  final String title;
  final double fontSize;
  final double width;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(maxWidth: width * 0.72),
    padding: EdgeInsets.symmetric(
      horizontal: fontSize * 0.6,
      vertical: fontSize * 0.24,
    ),
    decoration: BoxDecoration(
      color: AppColorsCommon.black.withValues(alpha: 0.28),
      borderRadius: BorderRadius.circular(AppSize.r4),
      border: Border.all(
        color: maktabaCoverGold.withValues(alpha: 0.4),
        width: AppSize.borderWidth,
      ),
    ),
    child: Text(
      title,
      maxLines: AppConstants.maxOneLine,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.font11W700White(
        context,
      ).copyWith(fontSize: fontSize, height: 1.1),
    ),
  );
}
