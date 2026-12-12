import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_headings.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_text.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_typography.dart';

/// Splits passages into paper-sized pages.
///
/// Measuring uses the same styles and the same body size as
/// [MaktabaReaderPageBody], so a page never overflows.
class MaktabaReaderPagination {
  const MaktabaReaderPagination({
    required this.bodySize,
    required this.textScaler,
    required this.typography,
  });

  final Size bodySize;
  final TextScaler textScaler;
  final MaktabaReaderTypography typography;

  static const double epsilon = 0.4;
  static const double badgeSize = 25;
  static const double hadithIndent = 35;

  MaktabaReaderDocument paginateOpeniti(
    List<PassageEntity> passages, {
    required bool showSections,
  }) {
    final pager = MaktabaReaderPager(this);
    var gap = 0.0;
    String? lastSection;

    for (final passage in passages) {
      final section = passage.section.trim();
      if (showSections && section.isNotEmpty && section != lastSection) {
        if (lastSection != null) {
          pager.addChapterBreak(gap: 22);
          gap = 22;
        }
        pager.addHeading(section, gap: lastSection == null ? 0 : gap);
        lastSection = section;
        gap = 10;
      }

      pager.addText(
        text: passage.text,
        style: typography.body,
        align: TextAlign.justify,
        gap: gap,
        kind: MaktabaReaderTextKind.body,
      );
      gap = 11;

      final reference = passage.reference.trim();
      if (reference.isNotEmpty) {
        pager.addReference(reference, gap: 4);
      }
    }
    return pager.finish();
  }

  // First hadith fragment leaves room for the circled number; continuations
  // keep the same indent so the column stays aligned.
  double badgeIndentFor(String number) => number.isEmpty ? 0 : hadithIndent;

  TextPainter painterFor(
    String text,
    TextStyle style,
    double width,
    TextAlign align,
  ) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.rtl,
    textAlign: align,
    textScaler: textScaler,
  )..layout(maxWidth: width);
}
