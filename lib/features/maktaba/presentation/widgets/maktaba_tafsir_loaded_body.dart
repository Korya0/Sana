import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_continuous_body.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paged_body.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_sheet_page.dart';

class MaktabaTafsirLoadedBody extends StatelessWidget {
  const MaktabaTafsirLoadedBody({
    required this.palette,
    required this.typography,
    required this.mode,
    required this.bookTitle,
    required this.sectionTitle,
    required this.pageController,
    required this.scrollController,
    required this.documentFor,
    required this.onApply,
    required this.onScroll,
    required this.onPageChanged,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final MaktabaReaderTypography typography;
  final MaktabaReaderMode mode;
  final String bookTitle;
  final String sectionTitle;
  final PageController pageController;
  final ScrollController scrollController;
  final MaktabaReaderDocument Function(Size pageSize) documentFor;
  final void Function(MaktabaReaderDocument document, Size pageSize) onApply;
  final void Function(
    ScrollNotification notification,
    MaktabaReaderDocument document,
    Size pageSize,
  )
  onScroll;
  final void Function(int index, MaktabaReaderDocument document) onPageChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final available = Size(constraints.maxWidth, constraints.maxHeight);
      if (available.width <= 0 || available.height <= 0) {
        return const SizedBox.shrink();
      }
      final pageSize = MaktabaPaperMetrics.paperSize(available, mode);
      final document = documentFor(pageSize);
      onApply(document, pageSize);
      if (document.isEmpty) return const SizedBox.shrink();

      Widget sheetPage(int index) => MaktabaReaderSheetPage(
        palette: palette,
        bookTitle: bookTitle,
        sectionTitle: sectionTitle,
        document: document,
        index: index,
        typography: typography,
        foldedCorner: mode == MaktabaReaderMode.paged,
      );

      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          onScroll(notification, document, pageSize);
          return false;
        },
        child: mode == MaktabaReaderMode.paged
            ? MaktabaReaderPagedBody(
                document: document,
                pageController: pageController,
                onPageChanged: (index) => onPageChanged(index, document),
                pageBuilder: sheetPage,
                palette: palette,
              )
            : MaktabaReaderContinuousBody(
                document: document,
                pageSize: pageSize,
                scrollController: scrollController,
                pageBuilder: sheetPage,
              ),
      );
    },
  );
}
