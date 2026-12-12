import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';

/// Gold ink used for the frame, the ornament and the metadata of every cover.
const Color maktabaCoverGold = Color(0xFFD8B978);

/// A drawn book cover: a leather background tinted by the category, a gold
/// double frame with a geometric pattern, the category at the top, then the
/// title, a gold hairline, the author and the death year.
///
/// Nothing is downloaded, so the cover needs no asset and no network. Every
/// text block scales down instead of overflowing when the text scaler grows.
class MaktabaBookCover extends StatelessWidget {
  const MaktabaBookCover({required this.book, super.key, this.onPressed});

  final BookEntity book;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cover = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final frameInset = (width * 0.055).clamp(4.0, 9.0);
        final innerPad = (width * 0.08).clamp(5.0, 12.0);
        final titleSize = (width * 0.145).clamp(9.0, 20.0);
        final smallSize = (width * 0.085).clamp(6.0, 11.0);
        final contentWidth =
            width - (2 * (frameInset + innerPad + AppSize.borderWidth));
        return DecoratedBox(
          decoration: BoxDecoration(
            color: maktabaCoverColor(book.categoryKey),
            borderRadius: BorderRadius.circular(AppSize.r8),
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
            borderRadius: BorderRadius.circular(AppSize.r8),
            child: CustomPaint(
              painter: const _MaktabaCoverPatternPainter(),
              child: Padding(
                padding: EdgeInsets.all(frameInset),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSize.r4),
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
                        Icon(
                          maktabaCategoryIcon(book.categoryKey),
                          size: (width * 0.16).clamp(10.0, 20.0),
                          color: maktabaCoverGold,
                        ),
                        const Spacer(),
                        _MaktabaCoverText(
                          text: book.title,
                          size: titleSize,
                          weight: FontWeight.w700,
                          color: AppColorsCommon.white,
                          maxLines: AppConstants.maxTwoLines,
                        ),
                        SizedBox(height: smallSize * 0.3),
                        Container(
                          height: 0.8,
                          width: contentWidth * 0.6,
                          color: maktabaCoverGold.withValues(alpha: 0.6),
                        ),
                        SizedBox(height: smallSize * 0.3),
                        if (book.author.isNotEmpty)
                          _MaktabaCoverText(
                            text: book.author,
                            size: smallSize,
                            weight: FontWeight.w500,
                            color: AppColorsCommon.white.withValues(
                              alpha: 0.85,
                            ),
                            maxLines: AppConstants.maxOneLine,
                          ),
                        if (book.authorDeathYear > 0) ...[
                          SizedBox(height: smallSize * 0.2),
                          _MaktabaCoverText(
                            text: AppStrings.maktabaAuthorDeath(
                              book.authorDeathYear,
                            ),
                            size: smallSize * 0.92,
                            weight: FontWeight.w700,
                            color: maktabaCoverGold,
                            maxLines: AppConstants.maxOneLine,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (onPressed == null) return cover;
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: book.title,
      excludeChildSemantics: true,
      child: cover,
    );
  }
}

// One line of cover text that shrinks to fit the width instead of clipping.
class _MaktabaCoverText extends StatelessWidget {
  const _MaktabaCoverText({
    required this.text,
    required this.size,
    required this.weight,
    required this.color,
    required this.maxLines,
  });

  final String text;
  final double size;
  final FontWeight weight;
  final Color color;
  final int maxLines;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.center,
      child: Text(
        text,
        maxLines: maxLines,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: AppFontsFamily.cairo,
          fontSize: size,
          fontWeight: weight,
          height: 1.15,
          color: color,
        ),
      ),
    ),
  );
}

// Faint geometric lattice printed on the leather, like a bound cover.
class _MaktabaCoverPatternPainter extends CustomPainter {
  const _MaktabaCoverPatternPainter();

  static const int _divisions = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = maktabaCoverGold.withValues(alpha: 0.08)
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;
    final step = size.width / _divisions;
    for (var index = 0; index <= _divisions; index++) {
      final offset = step * index;
      canvas
        ..drawLine(
          Offset(offset, 0),
          Offset(size.width, size.height - offset),
          paint,
        )
        ..drawLine(
          Offset(0, offset),
          Offset(size.width - offset, size.height),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _MaktabaCoverPatternPainter oldDelegate) =>
      false;
}
