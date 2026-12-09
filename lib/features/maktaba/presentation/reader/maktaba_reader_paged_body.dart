import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

// Paged mode: one sheet at a time over the next page waiting under it.
class MaktabaReaderPagedBody extends StatelessWidget {
  const MaktabaReaderPagedBody({
    required this.document,
    required this.pageController,
    required this.onPageChanged,
    required this.pageBuilder,
    required this.palette,
    super.key,
  });

  final MaktabaReaderDocument document;
  final PageController pageController;
  final ValueChanged<int> onPageChanged;
  final Widget Function(int index) pageBuilder;
  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: 14,
      end: 22,
      bottom: MaktabaPaperMetrics.pageGap,
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        // The next page waiting under the current one.
        Positioned(
          left: -7,
          top: 7,
          bottom: 7,
          right: 10,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.paperBack,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: palette.paperEdge),
            ),
          ),
        ),
        Positioned.fill(
          child: PageView.builder(
            controller: pageController,
            clipBehavior: Clip.none,
            itemCount: document.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) => pageBuilder(index),
          ),
        ),
      ],
    ),
  );
}
