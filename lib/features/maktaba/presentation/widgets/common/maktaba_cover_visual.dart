import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_frame.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_pattern_painter.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

// The live painted cover: leather tint, gold border and shadow, pattern and
// double frame. Rasterized into the cover image cache after its first paint.
class MaktabaCoverVisual extends StatelessWidget {
  const MaktabaCoverVisual({
    required this.book,
    required this.categoryTitle,
    required this.metadata,
    super.key,
  });

  final BookEntity book;
  final String categoryTitle;
  final String metadata;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSize.r12);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: maktabaCoverColor(book.categoryKey),
        borderRadius: radius,
        border: Border.all(
          color: maktabaCoverGold.withValues(alpha: 0.6),
          width: AppSize.borderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColorsCommon.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: const MaktabaCoverPatternPainter(),
          child: MaktabaCoverFrame(
            book: book,
            categoryTitle: categoryTitle,
            metadata: metadata,
          ),
        ),
      ),
    );
  }
}
