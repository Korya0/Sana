import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager_split.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pagination.dart';

extension MaktabaReaderPagerText on MaktabaReaderPager {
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

    final width = pagination.bodySize.width - badgeIndent;
    final minLine =
        (style.fontSize ?? 16) * (style.height ?? 1.2) + _lineSlack(style);
    var first = true;

    void appendWhole(double leading, double fullHeight) {
      draft.items.add(
        buildItem(
          text: rest,
          kind: kind,
          gap: leading,
          height: fullHeight,
          badge: first ? badge : null,
        ),
      );
      draft.used += leading + fullHeight;
      offset += rest.length + 1;
    }

    while (rest.isNotEmpty) {
      var leading = isEmptyDraft ? 0.0 : (first ? gap : 0.0);
      if (!isEmptyDraft && leading + minLine > remaining) {
        finishPage();
        leading = 0;
      }

      final available = math.max(remaining - leading, minLine);
      final painter = pagination.painterFor(rest, style, width, align);
      final fullHeight = math.max(
        painter.height,
        first && badge != null ? MaktabaReaderPagination.badgeSize : 0.0,
      );

      if (fullHeight <= available + MaktabaReaderPagination.epsilon) {
        appendWhole(leading, fullHeight);
        rest = '';
        break;
      }

      final chunk = splitText(rest, style, width, available, align);
      if (chunk.consumed <= 0 || chunk.text.isEmpty) {
        // A single line taller than the page: place it and let the page clip
        // rather than looping forever.
        appendWhole(leading, fullHeight);
        break;
      }

      final itemHeight = math.max(
        chunk.height,
        first && badge != null ? MaktabaReaderPagination.badgeSize : 0.0,
      );
      draft.items.add(
        buildItem(
          text: chunk.text,
          kind: kind,
          gap: leading,
          height: itemHeight,
          badge: first ? badge : null,
        ),
      );
      draft.used += leading + itemHeight;
      offset += chunk.consumed;
      rest = chunk.rest;
      first = false;
      finishPage();
    }
  }

  // Extra breathing room so measured text is never a hair taller than the
  // rendered Text widget because of rounding.
  double _lineSlack(TextStyle style) => (style.fontSize ?? 16) * 0.1;
}
