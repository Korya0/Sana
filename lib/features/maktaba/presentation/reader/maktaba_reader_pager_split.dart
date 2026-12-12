import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';

extension MaktabaReaderPagerSplit on MaktabaReaderPager {
  MaktabaReaderTextChunk splitText(
    String text,
    TextStyle style,
    double width,
    double maxHeight,
    TextAlign align,
  ) {
    final painter = pagination.painterFor(text, style, width, align);
    if (painter.height <= maxHeight) {
      return MaktabaReaderTextChunk(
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
    final fragmentPainter = pagination.painterFor(
      fragment,
      style,
      width,
      align,
    );

    return MaktabaReaderTextChunk(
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

class MaktabaReaderTextChunk {
  const MaktabaReaderTextChunk({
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
