import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_reader/maktaba_reader_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_reader_view.dart';

mixin MaktabaReaderDocumentBuildMixin
    on State<MaktabaReaderContent>, MaktabaReaderStateFields {
  MaktabaReaderDocument documentFor(
    MaktabaReaderState state,
    Size pageSize,
    MaktabaReaderTypography typography,
  ) {
    final passages = switch (state) {
      MaktabaReaderOpenitiLoaded(:final passages) => passages,
      MaktabaReaderHadithLoaded(:final passages) => passages,
      _ => null,
    };
    if (passages == null || passages.isEmpty) {
      return const MaktabaReaderDocument([]);
    }

    final textScaler = MediaQuery.textScalerOf(context);
    final key = Object.hash(
      identityHashCode(state),
      identityHashCode(passages),
      pageSize.width,
      pageSize.height,
      typography.body.fontSize,
      textScaler.scale(1),
      switch (state) {
        MaktabaReaderOpenitiLoaded(:final section) => section,
        MaktabaReaderHadithLoaded(:final sectionNumber) => sectionNumber,
        _ => null,
      },
      state is MaktabaReaderOpenitiLoaded ? state.query : null,
    );

    return documentCache.documentFor(
      key,
      () => _paginate(state, pageSize, textScaler, typography),
    );
  }

  MaktabaReaderDocument _paginate(
    MaktabaReaderState state,
    Size pageSize,
    TextScaler textScaler,
    MaktabaReaderTypography typography,
  ) {
    final pagination = MaktabaReaderPagination(
      bodySize: MaktabaPaperMetrics.bodySize(pageSize),
      textScaler: textScaler,
      typography: typography,
    );
    return switch (state) {
      MaktabaReaderOpenitiLoaded(
        :final passages,
        :final section,
        :final query,
      ) =>
        pagination.paginateOpeniti(
          passages,
          showSections: section == null && query.isEmpty,
        ),
      MaktabaReaderHadithLoaded(
        :final passages,
        :final sections,
        :final sectionNumber,
      ) =>
        pagination.paginateHadith(
          passages,
          sectionTitle: hadithSectionTitle(sections, sectionNumber),
        ),
      _ => const MaktabaReaderDocument([]),
    };
  }
}
