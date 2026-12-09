import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_ornament_divider.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_page_footer.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_running_head.dart';

// Padded column of one sheet: running head, ornament, body and footer.
class MaktabaPaperColumn extends StatelessWidget {
  const MaktabaPaperColumn({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    required this.pageNumber,
    required this.totalPages,
    required this.body,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;
  final int pageNumber;
  final int totalPages;
  final Widget body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: MaktabaPaperMetrics.padding,
    child: Column(
      children: [
        SizedBox(
          height: MaktabaPaperMetrics.runningHeadHeight,
          child: MaktabaRunningHead(
            palette: palette,
            bookTitle: bookTitle,
            sectionTitle: sectionTitle,
          ),
        ),
        const SizedBox(height: MaktabaPaperMetrics.headGap),
        MaktabaOrnamentDivider(palette: palette),
        const SizedBox(height: MaktabaPaperMetrics.dividerGap),
        Expanded(
          child: ClipRect(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: body,
            ),
          ),
        ),
        const SizedBox(height: MaktabaPaperMetrics.footerGap),
        SizedBox(
          height: MaktabaPaperMetrics.footerHeight,
          child: MaktabaPageFooter(
            palette: palette,
            pageNumber: pageNumber,
            totalPages: totalPages,
          ),
        ),
      ],
    ),
  );
}
