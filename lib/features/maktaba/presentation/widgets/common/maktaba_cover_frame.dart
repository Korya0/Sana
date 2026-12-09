import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_title_block.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_top_row.dart';

// Double gold frame scaled to the cover width, holding the top row and the
// title block.
class MaktabaCoverFrame extends StatelessWidget {
  const MaktabaCoverFrame({
    required this.book,
    required this.categoryTitle,
    required this.metadata,
    super.key,
  });

  final BookEntity book;
  final String categoryTitle;
  final String metadata;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final frameInset = (width * 0.055).clamp(4.0, 9.0);
      final innerPad = (width * 0.08).clamp(5.0, 12.0);
      final titleSize = (width * 0.145).clamp(11.0, 22.0);
      final smallSize = (width * 0.085).clamp(7.0, 12.0);
      final chipSize = (width * 0.078).clamp(6.5, 11.0);
      final badgeSide = (width * 0.2).clamp(14.0, 26.0);
      final contentWidth =
          width - (2 * (frameInset + innerPad + AppSize.borderWidth));

      return Padding(
        padding: EdgeInsets.all(frameInset),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.r8),
            border: Border.all(
              color: maktabaCoverGold.withValues(alpha: 0.45),
              width: AppSize.borderWidth,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: innerPad,
              vertical: innerPad * 0.8,
            ),
            child: Column(
              children: [
                MaktabaCoverTopRow(
                  categoryTitle: categoryTitle,
                  categoryKey: book.categoryKey,
                  chipSize: chipSize,
                  badgeSide: badgeSide,
                  contentWidth: contentWidth,
                ),
                const Spacer(),
                MaktabaCoverTitleBlock(
                  book: book,
                  metadata: metadata,
                  contentWidth: contentWidth,
                  titleSize: titleSize,
                  smallSize: smallSize,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
