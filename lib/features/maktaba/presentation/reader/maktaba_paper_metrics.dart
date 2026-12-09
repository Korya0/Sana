import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/domain/enums/maktaba_reader_mode.dart';

/// Fixed geometry of one paper sheet, shared with the paginator.
class MaktabaPaperMetrics {
  MaktabaPaperMetrics._();

  static const EdgeInsetsDirectional padding = EdgeInsetsDirectional.fromSTEB(
    27,
    22,
    27,
    14,
  );
  static const double runningHeadHeight = 17;
  static const double headGap = 12;
  static const double dividerHeight = 1;
  static const double dividerGap = 16;
  static const double footerGap = 12;
  static const double footerHeight = 15;
  static const double border = 1;

  // Vertical space between two paper sheets in both reader modes.
  static const double pageGap = 14;

  // The sheet size for the space a reader mode gives it.
  static Size paperSize(Size available, MaktabaReaderMode mode) {
    if (mode == MaktabaReaderMode.paged) {
      return Size(
        math.max(1, available.width - 14 - 22),
        math.max(1, available.height - pageGap),
      );
    }
    return Size(
      math.max(1, available.width - 32),
      math.max(1, available.height - pageGap),
    );
  }

  // The area the text can occupy inside the running head and footer.
  static Size bodySize(Size pageSize) {
    final width = pageSize.width - padding.horizontal - (border * 2);
    final height =
        pageSize.height -
        padding.vertical -
        runningHeadHeight -
        headGap -
        dividerHeight -
        dividerGap -
        footerGap -
        footerHeight -
        (border * 2);
    return Size(math.max(1, width), math.max(1, height));
  }
}
