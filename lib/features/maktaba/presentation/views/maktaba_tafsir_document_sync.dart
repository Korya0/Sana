import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';

mixin MaktabaTafsirDocumentSyncMixin
    on State<MaktabaTafsirContent>, MaktabaTafsirStateFields {
  // Reads the saved position once, after the surah finishes loading.
  void syncState(MaktabaTafsirState state) {
    if (restored || state is! MaktabaTafsirLoaded) return;
    restored = true;
    currentOffset = state.restoreOffset;
    pendingJumpOffset = state.restoreOffset;
  }

  void savePosition() {
    final currentCubit = cubit;
    if (currentCubit == null || currentCubit.isClosed) return;
    if (currentCubit.state is! MaktabaTafsirLoaded) return;
    unawaited(currentCubit.savePosition(currentOffset));
  }

  // Moves to the stored page once the new document and its controller exist.
  void applyDocument(
    MaktabaReaderDocument document,
    Size pageSize,
    MaktabaReaderMode mode,
  ) {
    final documentChanged =
        !identical(document, appliedDocument) || pageSize != appliedPageSize;
    final modeChanged = mode != appliedMode;
    if (!documentChanged && !modeChanged) return;

    appliedDocument = document;
    appliedPageSize = pageSize;
    appliedMode = mode;
    if (document.isEmpty) return;

    final target = pendingJumpOffset ?? currentOffset;
    pendingJumpOffset = null;
    currentOffset = target;
    final index = document.pageIndexForOffset(target);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mode == MaktabaReaderMode.paged) {
        if (pageController.hasClients) pageController.jumpToPage(index);
      } else if (scrollController.hasClients) {
        scrollController.jumpTo(
          index * (pageSize.height + MaktabaPaperMetrics.pageGap),
        );
      }
    });
  }

  void onPageChanged(int index, MaktabaReaderDocument document) {
    if (index < 0 || index >= document.length) return;
    currentOffset = document.pages[index].startOffset.toDouble();
    savePosition();
  }

  void onScroll(
    ScrollNotification notification,
    MaktabaReaderDocument document,
    Size pageSize,
  ) {
    if (document.isEmpty) return;
    final extent = pageSize.height + MaktabaPaperMetrics.pageGap;
    if (extent <= 0) return;
    final index = (notification.metrics.pixels / extent).round().clamp(
      0,
      document.length - 1,
    );
    currentOffset = document.pages[index].startOffset.toDouble();
    if (notification is ScrollEndNotification) savePosition();
  }
}
