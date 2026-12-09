import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/presentation/cubits/maktaba_tafsir/maktaba_tafsir_state.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_state_fields.dart';
import 'package:sana/features/maktaba/presentation/views/maktaba_tafsir_view.dart';

mixin MaktabaTafsirDocumentBuildMixin
    on State<MaktabaTafsirContent>, MaktabaTafsirStateFields {
  MaktabaReaderDocument documentFor(
    MaktabaTafsirLoaded state,
    List<TafsirAyahEntity> ayahs,
    Size pageSize,
    MaktabaReaderTypography typography,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final key = Object.hash(
      identityHashCode(state),
      identityHashCode(ayahs),
      pageSize.width,
      pageSize.height,
      typography.body.fontSize,
      textScaler.scale(1),
      widget.slug,
    );
    return documentCache.documentFor(
      key,
      () => MaktabaReaderPagination(
        bodySize: MaktabaPaperMetrics.bodySize(pageSize),
        textScaler: textScaler,
        typography: typography,
      ).paginateTafsir(ayahs, surahTitle: sourceTitle),
    );
  }
}
