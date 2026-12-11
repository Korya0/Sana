import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/azkar/data/constants/tasbeeh_constants.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/tasbeeh/tasbeeh_dot_ring.dart';
import 'package:sana/features/azkar/presentation/widgets/common/rolling_number_text.dart';

import 'azkar_widget_test_harness.dart';

void main() {
  group('tasbeehFilledDots', () {
    test('returns 0 when count is 0 or negative', () {
      expect(tasbeehFilledDots(count: 0, target: 33), 0);
      expect(tasbeehFilledDots(count: -5, target: 33), 0);
      expect(tasbeehFilledDots(count: 0), 0);
    });

    test('maps 1:1 when target is 33', () {
      expect(tasbeehFilledDots(count: 21, target: 33), 21);
      expect(tasbeehFilledDots(count: 33, target: 33), 33);
    });

    test('maps proportionally for target 100 and target 10', () {
      expect(tasbeehFilledDots(count: 33, target: 100), 11);
      expect(tasbeehFilledDots(count: 3, target: 10), 10);
    });

    test('maps across 999 counts in free mode', () {
      expect(tasbeehFilledDots(count: 21), 1);
      expect(tasbeehFilledDots(count: 500), 17);
      expect(tasbeehFilledDots(count: 999), 33);
    });

    test('clamps at 33 when count exceeds target', () {
      expect(tasbeehFilledDots(count: 50, target: 33), 33);
    });
  });

  group('tasbeehFreeModeCount', () {
    test('keeps values below 1000 and resets at 1000', () {
      expect(tasbeehFreeModeCount(0), 0);
      expect(tasbeehFreeModeCount(999), 999);
      expect(tasbeehFreeModeCount(1000), 0);
      expect(tasbeehFreeModeCount(1050), 0);
    });
  });

  group('TasbeehDotRing', () {
    testWidgets('shows final count after entry count-up', (tester) async {
      await pumpAzkarWidget(
        tester,
        const TasbeehDotRing(count: 21, target: 33),
      );

      final number = tester.widget<RollingNumberText>(
        find.byType(RollingNumberText),
      );
      expect(number.value, '21');
      expect(
        find.descendant(
          of: find.byType(TasbeehDotRing),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    });

    testWidgets('skips count-up when reduce motion is enabled', (tester) async {
      await pumpAzkarWidget(
        tester,
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: TasbeehDotRing(count: 21, target: 33),
        ),
        settle: false,
      );
      await tester.pump();

      expect(find.text('21'), findsOneWidget);
    });

    testWidgets('resets displayed count to 0 at 1000 in free mode', (
      tester,
    ) async {
      await pumpAzkarWidget(
        tester,
        const TasbeehDotRing(count: tasbeehFreeModeReset),
      );

      expect(find.text('0'), findsOneWidget);
    });
  });
}
