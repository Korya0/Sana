import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaTafsirLoadingBody extends StatelessWidget {
  const MaktabaTafsirLoadingBody({
    required this.palette,
    required this.title,
    required this.sourceTitle,
    required this.mode,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final String title;
  final String sourceTitle;
  final MaktabaReaderMode mode;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final pageSize = MaktabaPaperMetrics.paperSize(
        Size(constraints.maxWidth, constraints.maxHeight),
        mode,
      );
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSize.p16),
        child: SizedBox(
          height: pageSize.height,
          child: MaktabaReaderPageSkeleton(
            palette: palette,
            bookTitle: title,
            sectionTitle: sourceTitle,
          ),
        ),
      );
    },
  );
}
