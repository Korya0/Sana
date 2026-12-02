import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';

// Gold ink used for the frame, the ornament, the category icon and the
// metadata on every drawn cover.
const Color _coverGold = Color(0xFFD8B978);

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
    final metadata = _metadata(book);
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
            color: _coverGold.withValues(alpha: 0.6),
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
            painter: const _CoverPatternPainter(),
            child: LayoutBuilder(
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
                        color: _coverGold.withValues(alpha: 0.45),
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
                          // Category chip and icon, one at each end
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: _chip(
                                    context,
                                    title: categoryTitle,
                                    fontSize: chipSize,
                                    width: contentWidth,
                                  ),
                                ),
                              ),
                              _iconBadge(book.categoryKey, badgeSide),
                            ],
                          ),
                          const Spacer(),

                          // Title, gold hairline, author and death year
                          _scaledBlock(
                            width: contentWidth,
                            alignment: Alignment.bottomCenter,
                            child: Text(
                              book.title,
                              maxLines: AppConstants.maxTwoLines,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.font14W700White(context)
                                  .copyWith(
                                    fontSize: titleSize,
                                    height: 1.15,
                                    letterSpacing: 0,
                                  ),
                            ),
                          ),
                          _divider(contentWidth, smallSize),
                          if (book.author.isNotEmpty) ...[
                            _scaledBlock(
                              width: contentWidth,
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                book.author,
                                maxLines: AppConstants.maxOneLine,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.font12W500White(context)
                                    .copyWith(
                                      fontSize: smallSize,
                                      height: 1.2,
                                      color: AppColorsCommon.white.withValues(
                                        alpha: 0.85,
                                      ),
                                    ),
                              ),
                            ),
                            SizedBox(height: smallSize * 0.35),
                          ],
                          if (metadata.isNotEmpty)
                            _scaledBlock(
                              width: contentWidth,
                              alignment: Alignment.bottomCenter,
                              child: Text(
                                metadata,
                                maxLines: AppConstants.maxOneLine,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.font11W700White(context)
                                    .copyWith(
                                      fontSize: smallSize * 0.92,
                                      height: 1.2,
                                      color: _coverGold,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  // Rounded category label at the top-start corner of the cover
  Widget _chip(
    BuildContext context, {
    required String title,
    required double fontSize,
    required double width,
  }) => Container(
    constraints: BoxConstraints(maxWidth: width * 0.72),
    padding: EdgeInsets.symmetric(
      horizontal: fontSize * 0.6,
      vertical: fontSize * 0.24,
    ),
    decoration: BoxDecoration(
      color: AppColorsCommon.black.withValues(alpha: 0.28),
      borderRadius: BorderRadius.circular(AppSize.r4),
      border: Border.all(
        color: _coverGold.withValues(alpha: 0.4),
        width: AppSize.borderWidth,
      ),
    ),
    child: Text(
      title,
      maxLines: AppConstants.maxOneLine,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.font11W700White(context).copyWith(
        fontSize: fontSize,
        height: 1.1,
      ),
    ),
  );

  // Gold category icon in a bordered square at the top-end corner
  Widget _iconBadge(String categoryKey, double side) => Container(
    width: side,
    height: side,
    decoration: BoxDecoration(
      color: AppColorsCommon.black.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppSize.r4),
      border: Border.all(
        color: _coverGold.withValues(alpha: 0.4),
        width: AppSize.borderWidth,
      ),
    ),
    child: Icon(
      maktabaCategoryIcon(categoryKey),
      size: side * 0.58,
      color: _coverGold,
    ),
  );

  // Thin gold hairline centred under the title
  Widget _divider(double width, double fontSize) => Padding(
    padding: EdgeInsets.symmetric(vertical: fontSize * 0.7),
    child: SizedBox(
      width: width * 0.5,
      child: Divider(
        height: AppSize.borderWidth,
        thickness: AppSize.borderWidth,
        color: _coverGold.withValues(alpha: 0.75),
      ),
    ),
  );

  // Wraps one text block so it shrinks to fit instead of overflowing the
  // fixed cover height when the system text scaler grows.
  Widget _scaledBlock({
    required double width,
    required AlignmentGeometry alignment,
    required Widget child,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );

  // Death year when present, otherwise the file size
  String _metadata(BookEntity book) {
    if (book.authorDeathYear > 0) {
      return AppStrings.maktabaAuthorDeath(book.authorDeathYear);
    }
    return maktabaSizeLabel(book.sizeKb);
  }
}

// Large octagonal medallions in gold ink over the leather, then a vignette that
// darkens the bottom so the title block reads clearly; decorative only.
class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth
      ..color = _coverGold.withValues(alpha: 0.14);
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth
      ..color = _coverGold.withValues(alpha: 0.08);

    final step = size.width * 0.48;
    final radius = step * 0.66;
    for (var row = 0; row * step < size.height + step; row++) {
      for (var col = 0; col * step < size.width + step; col++) {
        final center = Offset(
          (col * step) + (row.isEven ? step * 0.5 : 0),
          row * step,
        );
        canvas.drawPath(_octagon(center, radius), outerPaint);
        canvas.drawPath(_octagon(center, radius * 0.6), innerPaint);
      }
    }

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.topCenter,
          radius: 1.15,
          colors: [
            AppColorsCommon.transparent,
            AppColorsCommon.black.withValues(alpha: 0.22),
          ],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  Path _octagon(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (math.pi / 4 * i) + (math.pi / 8);
      final point = Offset(
        center.dx + (radius * math.cos(angle)),
        center.dy + (radius * math.sin(angle)),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) => false;
}
