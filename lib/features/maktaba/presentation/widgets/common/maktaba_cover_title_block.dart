import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_divider.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_scaled_block.dart';

// Title, gold hairline, author and death year.
class MaktabaCoverTitleBlock extends StatelessWidget {
  const MaktabaCoverTitleBlock({
    required this.book,
    required this.metadata,
    required this.contentWidth,
    required this.titleSize,
    required this.smallSize,
    super.key,
  });

  final BookEntity book;
  final String metadata;
  final double contentWidth;
  final double titleSize;
  final double smallSize;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      MaktabaCoverScaledBlock(
        width: contentWidth,
        alignment: Alignment.bottomCenter,
        child: Text(
          book.title,
          maxLines: AppConstants.maxTwoLines,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTextStyles.font14W700White(context).copyWith(
            fontSize: titleSize,
            height: 1.15,
            letterSpacing: 0,
          ),
        ),
      ),
      MaktabaCoverDivider(width: contentWidth, fontSize: smallSize),
      if (book.author.isNotEmpty) ...[
        MaktabaCoverScaledBlock(
          width: contentWidth,
          alignment: Alignment.bottomCenter,
          child: Text(
            book.author,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.font12W500White(context).copyWith(
              fontSize: smallSize,
              height: 1.2,
              color: AppColorsCommon.white.withValues(alpha: 0.85),
            ),
          ),
        ),
        SizedBox(height: smallSize * 0.35),
      ],
      if (metadata.isNotEmpty)
        MaktabaCoverScaledBlock(
          width: contentWidth,
          alignment: Alignment.bottomCenter,
          child: Text(
            metadata,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.font11W700White(context).copyWith(
              fontSize: smallSize * 0.92,
              height: 1.2,
              color: maktabaCoverGold,
            ),
          ),
        ),
    ],
  );
}
