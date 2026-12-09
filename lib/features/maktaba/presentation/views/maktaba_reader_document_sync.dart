import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

mixin MaktabaReaderDocumentSyncMixin
    on State<MaktabaReaderContent>, MaktabaReaderStateFields {
  // Reads the saved position once per section / search, without rebuilding.
  void syncState(MaktabaReaderState state) {
    final newSection = switch (state) {
      MaktabaReaderOpenitiLoaded(:final section) => section,
      MaktabaReaderHadithLoaded(:final sectionNumber) => sectionNumber,
      _ => null,
    };
    final newQuery = state is MaktabaReaderOpenitiLoaded ? state.query : null;
    final restoreOffset = switch (state) {
      MaktabaReaderOpenitiLoaded(:final restoreOffset) => restoreOffset,
      MaktabaReaderHadithLoaded(:final restoreOffset) => restoreOffset,
      _ => 0.0,
    };

    final first = sectionKey == null && lastQuery == null;
    final sectionChanged = newSection != sectionKey;
    final queryChanged = newQuery != lastQuery;
    if (!first && !sectionChanged && !queryChanged) return;

    final previousQuery = lastQuery;
    sectionKey = newSection;
    lastQuery = newQuery;

    if (first || sectionChanged) {
      setPendingJump(restoreOffset);
      return;
    }

    // Search filters the passages, so its results start from the top. Leaving
    // the search returns to where the reader was before opening it.
    final startedSearch =
        newQuery != null &&
        newQuery.isNotEmpty &&
        (previousQuery == null || previousQuery.isEmpty);
    final endedSearch =
        (newQuery == null || newQuery.isEmpty) &&
        previousQuery != null &&
        previousQuery.isNotEmpty;

    if (startedSearch) {
      preSearchOffset = currentOffset;
      setPendingJump(0);
    } else if (endedSearch) {
      setPendingJump(preSearchOffset);
    } else {
      setPendingJump(0);
    }
  }

  void setPendingJump(double offset) {
    currentOffset = offset;
    pendingJumpOffset = offset;
  }

  void savePosition() {
    if (searching) return;
    final currentCubit = cubit;
    if (currentCubit == null || currentCubit.isClosed) return;
    if (currentCubit.state is! MaktabaReaderOpenitiLoaded &&
        currentCubit.state is! MaktabaReaderHadithLoaded) {
      return;
    }
    unawaited(currentCubit.savePosition(currentOffset));
  }
}
