import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_skeletons.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../views/maktaba_view_harness.dart';

final _skeletonizer = find.byWidgetPredicate(
  (widget) => widget is Skeletonizer,
);
final _bones = find.byWidgetPredicate((widget) => widget is Bone);

Future<void> _pumpSkeleton(WidgetTester tester, Widget sliver) =>
    pumpMaktabaView(
      tester,
      Scaffold(
        body: CustomScrollView(slivers: [sliver]),
      ),
    );

void _expectSkeleton(WidgetTester tester) {
  expect(_skeletonizer, findsOneWidget);
  expect(_bones, findsWidgets);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('home skeleton renders the shimmering placeholder', (
    tester,
  ) async {
    await _pumpSkeleton(tester, const MaktabaHomeSkeleton());

    _expectSkeleton(tester);
  });

  testWidgets('cover grid skeleton renders with an optional filter', (
    tester,
  ) async {
    await _pumpSkeleton(
      tester,
      const MaktabaCoverGridSkeleton(showFilter: true),
    );

    _expectSkeleton(tester);
  });

  testWidgets('book details skeleton renders the details layout', (
    tester,
  ) async {
    await _pumpSkeleton(tester, const MaktabaBookDetailsSkeleton());

    _expectSkeleton(tester);
  });

  testWidgets('reader skeleton renders the passage placeholders', (
    tester,
  ) async {
    await _pumpSkeleton(tester, const MaktabaReaderSkeleton());

    _expectSkeleton(tester);
  });

  testWidgets('tafsir skeleton renders the ayah placeholders', (tester) async {
    await _pumpSkeleton(tester, const MaktabaTafsirSkeleton());

    _expectSkeleton(tester);
  });
}
