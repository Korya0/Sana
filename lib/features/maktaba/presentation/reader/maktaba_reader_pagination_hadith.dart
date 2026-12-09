import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_headings.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_text.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pagination.dart';

extension MaktabaReaderHadithPagination on MaktabaReaderPagination {
  MaktabaReaderDocument paginateHadith(
    List<PassageEntity> passages, {
    String? sectionTitle,
  }) {
    final pager = MaktabaReaderPager(this);
    var gap = 0.0;
    final title = sectionTitle?.trim() ?? '';
    if (title.isNotEmpty) {
      pager.addHeading(title, gap: 0);
      gap = 16;
    }

    for (final passage in passages) {
      final number = passage.reference.trim();
      pager.addText(
        text: passage.text,
        style: typography.hadith,
        align: TextAlign.justify,
        gap: gap,
        kind: MaktabaReaderTextKind.hadith,
        badge: number.isEmpty ? null : number,
        badgeIndent: badgeIndentFor(number),
      );
      gap = 15;

      final note = passage.note?.trim() ?? '';
      if (note.isNotEmpty) {
        pager.addNote(
          note,
          gap: 6,
          indent: MaktabaReaderPagination.hadithIndent,
        );
      }
    }
    return pager.finish();
  }
}
