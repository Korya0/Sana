import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/entities/tafsir_ayah_entity.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

// A piece of a printed page. Every item knows the empty space that precedes it
// so the page body can reproduce the exact rhythm used while measuring.
sealed class MaktabaReaderPageItem {
  const MaktabaReaderPageItem({
    required this.leadingGap,
    required this.height,
  });

  final double leadingGap;
  final double height;
}

class MaktabaReaderHeadingItem extends MaktabaReaderPageItem {
  const MaktabaReaderHeadingItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderTextItem extends MaktabaReaderPageItem {
  const MaktabaReaderTextItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderHadithItem extends MaktabaReaderPageItem {
  const MaktabaReaderHadithItem({
    required this.text,
    required super.leadingGap,
    required super.height,
    this.number,
  });

  final String text;

  /// Circled hadith number, shown only on the first fragment.
  final String? number;
}

class MaktabaReaderAyahItem extends MaktabaReaderPageItem {
  const MaktabaReaderAyahItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderNoteItem extends MaktabaReaderPageItem {
  const MaktabaReaderNoteItem({
    required this.text,
    required super.leadingGap,
    required super.height,
    this.indent = 0,
  });

  final String text;
  final double indent;
}

class MaktabaReaderReferenceItem extends MaktabaReaderPageItem {
  const MaktabaReaderReferenceItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderTafsirMarkerItem extends MaktabaReaderPageItem {
  const MaktabaReaderTafsirMarkerItem({
    required super.leadingGap,
    required super.height,
  });
}

class MaktabaReaderPage {
  const MaktabaReaderPage({
    required this.items,
    required this.startOffset,
  });

  final List<MaktabaReaderPageItem> items;

  /// Character offset of the first passage text on this page, used to resume
  /// reading even after the page size or font size changes.
  final int startOffset;
}

enum MaktabaReaderTextKind { body, hadith, ayah }

class MaktabaReaderDocument {
  const MaktabaReaderDocument(this.pages);

  final List<MaktabaReaderPage> pages;

  bool get isEmpty => pages.isEmpty;

  int get length => pages.length;

  // Page that contains the saved character offset, clamped to the document.
  int pageIndexForOffset(double offset) {
    if (pages.isEmpty) return 0;
    final target = offset.isFinite ? offset.round() : 0;
    var index = 0;
    for (var i = 0; i < pages.length; i++) {
      if (pages[i].startOffset <= target) {
        index = i;
      } else {
        break;
      }
    }
    return index;
  }
}

/// Splits passages into paper-sized pages.
///
/// Measuring uses the same styles and the same body size as
/// [MaktabaReaderPageBody], so a page never overflows and both reader modes
/// share one pagination.
class MaktabaReaderPagination {
  const MaktabaReaderPagination({
    required this.bodySize,
    required this.textScaler,
    required this.typography,
  });

  final Size bodySize;
  final TextScaler textScaler;
  final MaktabaReaderTypography typography;

  static const double _epsilon = 0.4;
  static const double _badgeSize = 25;
  static const double _hadithIndent = 35;

  MaktabaReaderDocument paginateOpeniti(
    List<PassageEntity> passages, {
    required bool showSections,
  }) {
    final pager = _Pager(this);
    var gap = 0.0;
    String? lastSection;

    for (final passage in passages) {
      final section = passage.section.trim();
      if (showSections && section.isNotEmpty && section != lastSection) {
        pager.addHeading(section, gap: lastSection == null ? 0 : 18);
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

  MaktabaReaderDocument paginateHadith(
    List<PassageEntity> passages, {
    String? sectionTitle,
  }) {
    final pager = _Pager(this);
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
        badgeIndent: _badgeIndent(number),
      );
      gap = 15;

      final note = passage.note?.trim() ?? '';
      if (note.isNotEmpty) {
        pager.addNote(note, gap: 6, indent: _hadithIndent);
      }
    }
    return pager.finish();
  }

  MaktabaReaderDocument paginateTafsir(
    List<TafsirAyahEntity> ayahs, {
    String? surahTitle,
  }) {
    final pager = _Pager(this);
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

  // First hadith fragment leaves room for the circled number; continuations
  // keep the same indent so the column stays aligned.
  double _badgeIndent(String number) => number.isEmpty ? 0 : _hadithIndent;

  TextPainter _painter(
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

class _Pager {
  _Pager(this._pagination);

  final MaktabaReaderPagination _pagination;

  final List<MaktabaReaderPage> _pages = [];
  var _draft = _PageDraft(0);
  int _offset = 0;

  double get _remaining => _pagination.bodySize.height - _draft.used;

  bool get _isEmpty => _draft.items.isEmpty;

  MaktabaReaderDocument finish() {
    if (_draft.items.isNotEmpty) _finishPage();
    return MaktabaReaderDocument(List.unmodifiable(_pages));
  }

  void _finishPage() {
    if (_draft.items.isEmpty) return;
    _pages.add(
      MaktabaReaderPage(
        items: List.unmodifiable(_draft.items),
        startOffset: _draft.startOffset,
      ),
    );
    _draft = _PageDraft(_offset);
  }

  void _place(
    MaktabaReaderPageItem Function(double gap) build,
    double height,
    double gap,
  ) {
    if (_isEmpty) {
      gap = 0;
    } else if (gap + height > _remaining + MaktabaReaderPagination._epsilon) {
      _finishPage();
      gap = 0;
    }
    _draft.items.add(build(gap));
    _draft.used += gap + height;
  }

  void addHeading(String text, {required double gap}) {
    final style = _pagination.typography.heading;
    final painter = _pagination._painter(
      text,
      style,
      _pagination.bodySize.width,
      TextAlign.center,
    );
    _place(
      (gap) => MaktabaReaderHeadingItem(
        text: text,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }

  void addMarker({required double gap}) {
    const height = 15.0;
    _place(
      (gap) => MaktabaReaderTafsirMarkerItem(
        leadingGap: gap,
        height: height,
      ),
      height,
      gap,
    );
  }

  void addNote(String text, {required double gap, double indent = 0}) {
    final style = _pagination.typography.note;
    final painter = _pagination._painter(
      text,
      style,
      _pagination.bodySize.width - indent,
      TextAlign.start,
    );
    _place(
      (gap) => MaktabaReaderNoteItem(
        text: text,
        indent: indent,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }

  void addReference(String reference, {required double gap}) {
    final text = '﴿$reference﴾';
    final style = _pagination.typography.reference;
    final painter = _pagination._painter(
      text,
      style,
      _pagination.bodySize.width,
      TextAlign.start,
    );
    _place(
      (gap) => MaktabaReaderReferenceItem(
        text: text,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }

  void addText({
    required String text,
    required TextStyle style,
    required TextAlign align,
    required double gap,
    required MaktabaReaderTextKind kind,
    String? badge,
    double badgeIndent = 0,
  }) {
    var rest = text.trim();
    if (rest.isEmpty) return;

    final width = _pagination.bodySize.width - badgeIndent;
    final minLine =
        (style.fontSize ?? 16) * (style.height ?? 1.2) + _lineSlack(style);
    var first = true;

    while (rest.isNotEmpty) {
      var leading = _isEmpty ? 0.0 : (first ? gap : 0.0);
      if (!_isEmpty && leading + minLine > _remaining) {
        _finishPage();
        leading = 0;
      }

      final available = math.max(_remaining - leading, minLine);
      final painter = _pagination._painter(rest, style, width, align);
      final fullHeight = math.max(
        painter.height,
        first && badge != null ? MaktabaReaderPagination._badgeSize : 0.0,
      );

      if (fullHeight <= available + MaktabaReaderPagination._epsilon) {
        _draft.items.add(
          _buildItem(
            text: rest,
            kind: kind,
            gap: leading,
            height: fullHeight,
            badge: first ? badge : null,
          ),
        );
        _draft.used += leading + fullHeight;
        _offset += rest.length + 1;
        rest = '';
        break;
      }

      final chunk = _split(rest, style, width, available, align);
      if (chunk.consumed <= 0 || chunk.text.isEmpty) {
        // A single line taller than the page: place it and let the page clip
        // rather than looping forever.
        _draft.items.add(
          _buildItem(
            text: rest,
            kind: kind,
            gap: leading,
            height: fullHeight,
            badge: first ? badge : null,
          ),
        );
        _draft.used += leading + fullHeight;
        _offset += rest.length + 1;
        break;
      }

      final itemHeight = math.max(
        chunk.height,
        first && badge != null ? MaktabaReaderPagination._badgeSize : 0.0,
      );
      _draft.items.add(
        _buildItem(
          text: chunk.text,
          kind: kind,
          gap: leading,
          height: itemHeight,
          badge: first ? badge : null,
        ),
      );
      _draft.used += leading + itemHeight;
      _offset += chunk.consumed;
      rest = chunk.rest;
      first = false;
      _finishPage();
    }
  }

  MaktabaReaderPageItem _buildItem({
    required String text,
    required MaktabaReaderTextKind kind,
    required double gap,
    required double height,
    required String? badge,
  }) {
    switch (kind) {
      case MaktabaReaderTextKind.hadith:
        return MaktabaReaderHadithItem(
          text: text,
          number: badge,
          leadingGap: gap,
          height: height,
        );
      case MaktabaReaderTextKind.ayah:
        return MaktabaReaderAyahItem(
          text: text,
          leadingGap: gap,
          height: height,
        );
      case MaktabaReaderTextKind.body:
        return MaktabaReaderTextItem(
          text: text,
          leadingGap: gap,
          height: height,
        );
    }
  }

  // Extra breathing room so measured text is never a hair taller than the
  // rendered Text widget because of rounding.
  double _lineSlack(TextStyle style) => (style.fontSize ?? 16) * 0.1;

  _TextChunk _split(
    String text,
    TextStyle style,
    double width,
    double maxHeight,
    TextAlign align,
  ) {
    final painter = _pagination._painter(text, style, width, align);
    if (painter.height <= maxHeight) {
      return _TextChunk(
        text: text,
        rest: '',
        height: painter.height,
        consumed: text.length,
      );
    }

    final metrics = painter.computeLineMetrics();
    var used = 0.0;
    var lines = 0;
    for (final metric in metrics) {
      if (lines > 0 && used + metric.height > maxHeight) break;
      used += metric.height;
      lines++;
    }
    if (lines == 0) lines = 1;

    final line = metrics[math.min(lines - 1, metrics.length - 1)];
    final lineTop = line.baseline - line.ascent;
    final position = painter.getPositionForOffset(
      Offset(width / 2, lineTop + line.height / 2),
    );
    final boundary = painter.getLineBoundary(position);
    var end = boundary.end;

    if (end <= 0 || end >= text.length) {
      end = (text.length * maxHeight / painter.height).floor();
    }
    end = end.clamp(1, text.length);
    end = _movePastCombining(text, end);

    final fragment = text.substring(0, end).trimRight();
    final rawRest = text.substring(end);
    final trimmedRest = rawRest.trimLeft();
    final consumed = end + (rawRest.length - trimmedRest.length);
    final fragmentPainter = _pagination._painter(
      fragment,
      style,
      width,
      align,
    );

    return _TextChunk(
      text: fragment,
      rest: trimmedRest,
      height: fragmentPainter.height,
      consumed: consumed,
    );
  }

  // Never break between an Arabic letter and its diacritic.
  int _movePastCombining(String text, int index) {
    var end = index;
    while (end < text.length && _isCombining(text.codeUnitAt(end))) {
      end++;
    }
    return end;
  }

  bool _isCombining(int code) =>
      (code >= 0x064B && code <= 0x065F) ||
      code == 0x0670 ||
      (code >= 0x06D6 && code <= 0x06ED);
}

class _PageDraft {
  _PageDraft(this.startOffset);

  final int startOffset;
  final List<MaktabaReaderPageItem> items = [];
  double used = 0;
}

class _TextChunk {
  const _TextChunk({
    required this.text,
    required this.rest,
    required this.height,
    required this.consumed,
  });

  final String text;
  final String rest;
  final double height;
  final int consumed;
}
