import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';

// Continuous mode: every sheet stacked in one scrolling list.
class MaktabaReaderContinuousBody extends StatelessWidget {
  const MaktabaReaderContinuousBody({
    required this.document,
    required this.pageSize,
    required this.scrollController,
    required this.pageBuilder,
    super.key,
  });

  final MaktabaReaderDocument document;
  final Size pageSize;
  final ScrollController scrollController;
  final Widget Function(int index) pageBuilder;

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: scrollController,
    padding: EdgeInsets.zero,
    scrollCacheExtent: ScrollCacheExtent.pixels(pageSize.height * 2),
    itemExtent: pageSize.height + MaktabaPaperMetrics.pageGap,
    itemCount: document.length,
    itemBuilder: (context, index) => Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        bottom: MaktabaPaperMetrics.pageGap,
      ),
      child: SizedBox(height: pageSize.height, child: pageBuilder(index)),
    ),
  );
}
