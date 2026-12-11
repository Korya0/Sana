import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Asserts that no attached scroll position has extra scrollable extent.
///
/// A screen whose content fits must have `extentAfter == 0` for every
/// `Scrollable` in the tree. Used by the Qibla and Azkar scroll regressions.
void expectNoExtraScroll(
  WidgetTester tester, {
  String reason = '',
  AxisDirection axis = AxisDirection.down,
}) {
  final scrollables = tester.stateList<ScrollableState>(
    find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axisDirection == axis,
    ),
  );
  for (final scrollable in scrollables) {
    expect(
      scrollable.position.extentAfter,
      0.0,
      reason: reason.isEmpty
          ? 'screen must not scroll when all content fits'
          : reason,
    );
  }
  expect(scrollables, isNotEmpty);
}
