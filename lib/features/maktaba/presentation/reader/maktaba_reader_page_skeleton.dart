import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:skeletonizer/skeletonizer.dart';

class MaktabaReaderPageSkeleton extends StatelessWidget {
  const MaktabaReaderPageSkeleton({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;

  @override
  Widget build(BuildContext context) => MaktabaPaperPage(
    palette: palette,
    bookTitle: bookTitle,
    sectionTitle: sectionTitle,
    pageNumber: 0,
    totalPages: 0,
    body: const Skeletonizer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Bone.multiText(lines: 9),
          SizedBox(height: 18),
          Bone.multiText(lines: 7),
        ],
      ),
    ),
  );
}
