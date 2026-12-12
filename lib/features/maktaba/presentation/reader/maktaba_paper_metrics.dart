import 'dart:math' as math;

import 'package:flutter/material.dart';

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
  // Tall enough for the ornament diamond: in a 1px box the diamond was
  // squashed into a bright accent bar across the rule.
  static const double dividerHeight = 7;
  static const double dividerGap = 16;
  static const double footerGap = 12;
  static const double footerHeight = 15;
  static const double border = 1;

  // Vertical space between two paper sheets.
  static const double pageGap = 14;

  // Horizontal inset of a sheet inside the viewport.
  static const double sideInset = 16;

  // The sheet size for the space the reader gives it.
  static Size paperSize(Size available) => Size(
    math.max(1, available.width - (sideInset * 2)),
    math.max(1, available.height - pageGap),
  );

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

  // Distance one page occupies in the scrolling list.
  static double pageExtent(double pageHeight) => pageHeight + pageGap;
}
