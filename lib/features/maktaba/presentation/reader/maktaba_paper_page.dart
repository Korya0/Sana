import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_page_corner_painter.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_column.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_spine_shadow.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

export 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
export 'package:sana/features/maktaba/presentation/reader/maktaba_reader_desk.dart';
export 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_body.dart';
export 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_skeleton.dart';
export 'package:sana/features/maktaba/presentation/reader/maktaba_reader_top_bar.dart';

/// One printed page: running head, ornament, body, page number and an optional
/// folded corner in paged mode.
class MaktabaPaperPage extends StatelessWidget {
  const MaktabaPaperPage({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    required this.pageNumber,
    required this.totalPages,
    required this.body,
    super.key,
    this.foldedCorner = false,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;
  final int pageNumber;
  final int totalPages;
  final Widget body;
  final bool foldedCorner;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.paper,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: palette.paperEdge),
      boxShadow: [
        BoxShadow(
          color: palette.paperShadow,
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: palette.paperShadow.withValues(alpha: 0.35),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          MaktabaPaperSpineShadow(palette: palette),
          MaktabaPaperColumn(
            palette: palette,
            bookTitle: bookTitle,
            sectionTitle: sectionTitle,
            pageNumber: pageNumber,
            totalPages: totalPages,
            body: body,
          ),
          if (foldedCorner)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: CustomPaint(
                size: const Size(30, 30),
                painter: MaktabaPageCornerPainter(palette),
              ),
            ),
        ],
      ),
    ),
  );
}
