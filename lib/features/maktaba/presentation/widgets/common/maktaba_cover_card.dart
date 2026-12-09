import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_frame.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_pattern_painter.dart';

/// A drawn book cover: a leather background tinted by the category, a gold
/// double frame and geometric pattern, the category name and icon on top, then
/// the title, a gold hairline and the author and death year near the bottom.
///
/// Nothing is downloaded — the cover is painted, so it works offline and adds
/// no assets. Every text block scales down instead of overflowing when the
/// text scaler grows.
class MaktabaCoverCard extends StatelessWidget {
  const MaktabaCoverCard({
    required this.book,
    required this.onPressed,
    super.key,
  });

  final BookEntity book;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final categoryTitle = maktabaCategoryTitle(book.categoryKey);
    final metadata = maktabaCoverMetadata(book);
    final subtitle = maktabaBookSubtitle(book, includeCategory: true);
    final radius = BorderRadius.circular(AppSize.r12);
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: subtitle.isEmpty ? book.title : '${book.title}، $subtitle',
      excludeChildSemantics: true,
      child: DecoratedBox(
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
      ),
    );
  }
}
