import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_category_display.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_formatters.dart';

/// A drawn book cover: the category color with a geometric pattern, the
/// category name and icon on top, the title and author in the middle, and the
/// death year or file size under a hairline divider.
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
    return AppPressable(
      onPressed: onPressed,
      semanticLabel: subtitle.isEmpty ? book.title : '${book.title}، $subtitle',
      excludeChildSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: maktabaCoverColor(book.categoryKey),
          borderRadius: BorderRadius.circular(AppSize.r16),
          border: Border.all(
            color: AppColorsCommon.white.withValues(
              alpha: AppConstants.opacitySubtle,
            ),
            width: AppSize.borderWidth,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSize.r16),
          child: CustomPaint(
            painter: const _CoverPatternPainter(),
            child: Padding(
              padding: EdgeInsets.all(AppSize.p12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final contentWidth = constraints.maxWidth;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category label and icon
                      _scaledBlock(
                        width: contentWidth,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                categoryTitle,
                                maxLines: AppConstants.maxOneLine,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.font11W700White(context),
                              ),
                            ),
                            AppGap.w(AppSize.p4),
                            Icon(
                              maktabaCategoryIcon(book.categoryKey),
                              size: AppSize.icon16,
                              color: AppColorsCommon.white,
                            ),
                          ],
                        ),
                      ),
                      AppGap.h(AppSize.p8),

                      // Title and author, centred in the leftover space
                      Expanded(
                        child: _scaledBlock(
                          width: contentWidth,
                          alignment: AlignmentDirectional.centerStart,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                maxLines: AppConstants.maxTwoLines,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.font14W700White(context),
                              ),
                              if (book.author.isNotEmpty) ...[
                                AppGap.h(AppSize.p4),
                                Text(
                                  book.author,
                                  maxLines: AppConstants.maxOneLine,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.font12W500White(context),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // Hairline divider and metadata
                      Container(
                        height: AppSize.borderWidth,
                        color: AppColorsCommon.white.withValues(
                          alpha: AppConstants.opacityGhost,
                        ),
                      ),
                      if (metadata.isNotEmpty) ...[
                        AppGap.h(AppSize.p4),
                        _scaledBlock(
                          width: contentWidth,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            metadata,
                            maxLines: AppConstants.maxOneLine,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.font11W700White(context),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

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

// Subtle diamond lattice over the cover color; decorative and theme-free.
class _CoverPatternPainter extends CustomPainter {
  const _CoverPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColorsCommon.white.withValues(
        alpha: AppConstants.opacityGhost,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth;

    final step = AppSize.p24;
    final radius = AppSize.p6;
    for (var x = -step; x < size.width + step; x += step) {
      for (var y = -step; y < size.height + step; y += step) {
        final path = Path()
          ..moveTo(x, y - radius)
          ..lineTo(x + radius, y)
          ..lineTo(x, y + radius)
          ..lineTo(x - radius, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CoverPatternPainter oldDelegate) => false;
}
