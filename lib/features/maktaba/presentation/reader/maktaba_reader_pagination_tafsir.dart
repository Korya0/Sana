import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_headings.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_text.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pagination.dart';

extension MaktabaReaderTafsirPagination on MaktabaReaderPagination {
  MaktabaReaderDocument paginateTafsir(
    List<TafsirAyahEntity> ayahs, {
    String? surahTitle,
  }) {
    final pager = MaktabaReaderPager(this);
    var gap = 0.0;
    final title = surahTitle?.trim() ?? '';
    if (title.isNotEmpty) {
      pager.addHeading(title, gap: 0);
      gap = 14;
    }

    for (final ayah in ayahs) {
      final text = ayah.text.trim();
      final numbered = text.isEmpty
          ? '﴿${ayah.number}﴾'
          : '$text ﴿${ayah.number}﴾';
      pager.addText(
        text: numbered,
        style: typography.ayah,
        align: TextAlign.center,
        gap: gap,
        kind: MaktabaReaderTextKind.ayah,
      );
      gap = 22;

      pager.addMarker(gap: 14);

      final tafsir = ayah.tafsir.trim();
      if (tafsir.isEmpty) {
        pager.addNote(AppStrings.maktabaTafsirNoText, gap: 8);
      } else {
        pager.addText(
          text: tafsir,
          style: typography.body,
          align: TextAlign.justify,
          gap: 8,
          kind: MaktabaReaderTextKind.body,
        );
      }
    }
    return pager.finish();
  }
}
