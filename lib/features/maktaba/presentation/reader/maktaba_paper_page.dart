import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_ornament_divider.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_page_footer.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_running_head.dart';

/// One printed sheet: running head, ornament, body and page number.
class MaktabaPaperPage extends StatelessWidget {
  const MaktabaPaperPage({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    required this.pageNumber,
    required this.totalPages,
    required this.body,
    super.key,
  });

  final MaktabaReaderColors palette;
  final String bookTitle;
  final String sectionTitle;
  final int pageNumber;
  final int totalPages;
  final Widget body;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: palette.paper,
      borderRadius: BorderRadius.circular(AppSize.r12),
      border: Border.all(color: palette.paperEdge),
      boxShadow: [
        BoxShadow(
          color: palette.paperShadow,
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppSize.r12),
      child: Padding(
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
                child: Align(
                  alignment: AlignmentDirectional.topStart,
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
      ),
    ),
  );
}
