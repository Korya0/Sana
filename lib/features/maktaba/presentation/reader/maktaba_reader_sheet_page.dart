import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

// One sheet of a reader document with its running head and page number.
class MaktabaReaderSheetPage extends StatelessWidget {
  const MaktabaReaderSheetPage({
    required this.palette,
    required this.bookTitle,
    required this.sectionTitle,
    required this.document,
    required this.index,
    required this.typography,
    super.key,
    this.foldedCorner = false,
  });

  final MaktabaReaderPalette palette;
  final String bookTitle;
  final String sectionTitle;
  final MaktabaReaderDocument document;
  final int index;
  final MaktabaReaderTypography typography;
  final bool foldedCorner;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: MaktabaPaperPage(
      palette: palette,
      bookTitle: bookTitle,
      sectionTitle: sectionTitle,
      pageNumber: index + 1,
      totalPages: document.length,
      foldedCorner: foldedCorner,
      body: MaktabaReaderPageBody(
        page: document.pages[index],
        typography: typography,
        palette: palette,
      ),
    ),
  );
}
