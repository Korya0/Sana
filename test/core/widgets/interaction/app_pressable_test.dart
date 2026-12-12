import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/widgets/app_pressable.dart';

import '../../../helpers/locale_app_harness.dart';

const _key = ValueKey('pressable');

void main() {
  group('AppPressable', () {
    testWidgets('ignores taps inside the cooldown window', (tester) async {
      var taps = 0;
      await _pump(
        tester,
        onPressed: () => taps++,
        cooldown: AppDurations.ms120,
      );
      final target = find.byKey(_key);

      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 110));
      expect(taps, 1);

      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 110));
      expect(taps, 1);

      await tester.pump(const Duration(milliseconds: 130));
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 110));
      expect(taps, 2);
    });

    testWidgets('keeps rapid taps without a cooldown', (tester) async {
      var taps = 0;
      await _pump(tester, onPressed: () => taps++);
      final target = find.byKey(_key);

      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 110));
      expect(taps, 1);

      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 110));
      expect(taps, 2);
    });

    testWidgets('ignores a second finger on the same surface', (tester) async {
      var taps = 0;
      await _pump(tester, onPressed: () => taps++);
      final center = tester.getCenter(find.byKey(_key));

      final first = await tester.startGesture(center, pointer: 1);
      final second = await tester.startGesture(center, pointer: 2);
      await tester.pump(const Duration(milliseconds: 60));
      await first.up();
      await second.up();
      await tester.pump(const Duration(milliseconds: 250));

      expect(taps, 0);
    });

    testWidgets('ignores a second finger on a long press', (tester) async {
      var longPresses = 0;
      await _pump(
        tester,
        onPressed: () {},
        onLongPress: () => longPresses++,
      );
      final center = tester.getCenter(find.byKey(_key));

      final first = await tester.startGesture(center, pointer: 1);
      final second = await tester.startGesture(center, pointer: 2);
      await tester.pump(const Duration(milliseconds: 700));
      await first.up();
      await second.up();
      await tester.pump(const Duration(milliseconds: 250));

      expect(longPresses, 0);
    });

    testWidgets('fires a single-finger long press once without a tap', (
      tester,
    ) async {
      var taps = 0;
      var longPresses = 0;
      await _pump(
        tester,
        onPressed: () => taps++,
        onLongPress: () => longPresses++,
      );
      final center = tester.getCenter(find.byKey(_key));

      final gesture = await tester.startGesture(center);
      await tester.pump(const Duration(milliseconds: 700));

      expect(longPresses, 1);
      expect(taps, 0);

      await gesture.up();
      await tester.pump(const Duration(milliseconds: 250));

      expect(longPresses, 1);
      expect(taps, 0);
    });

    testWidgets('forwards the semantic value to its semantics node', (
      tester,
    ) async {
      await _pump(
        tester,
        onPressed: () {},
        semanticLabel: 'counter',
        semanticValue: '3',
      );

      final handle = tester.ensureSemantics();
      final node = tester.getSemantics(find.byKey(_key));
      expect(node.value, '3');
      handle.dispose();
    });

    testWidgets('activates once on keyboard enter when focused', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, onPressed: () => taps++);

      final childElement = tester.element(
        find
            .descendant(
              of: find.byType(Focus),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      Focus.of(childElement).requestFocus();
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 110));

      expect(taps, 1);
    });

    testWidgets('holds a quick tap until the minimum visible window passes', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, onPressed: () => taps++);
      final center = tester.getCenter(find.byKey(_key));

      final gesture = await tester.startGesture(center);
      await tester.pump();
      await gesture.up();

      await tester.pump(const Duration(milliseconds: 50));
      expect(taps, 0);

      await tester.pump(const Duration(milliseconds: 60));
      expect(taps, 1);
    });

    testWidgets('meets the accessibility guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, onPressed: () {}, semanticLabel: 'اضغط');
      await tester.pump();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      handle.dispose();
    });
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required VoidCallback onPressed,
  VoidCallback? onLongPress,
  String? semanticLabel,
  String? semanticValue,
  Duration cooldown = Duration.zero,
}) async {
  await tester.pumpWidget(
    localeApp(
      builder: (context, child) {
        AppSize.init(context);
        return child!;
      },
      home: Scaffold(
        body: Center(
          child: AppPressable(
            key: _key,
            onPressed: onPressed,
            onLongPress: onLongPress,
            semanticLabel: semanticLabel,
            semanticValue: semanticValue,
            tapCooldown: cooldown,
            child: const SizedBox(width: 120, height: 120),
          ),
        ),
      ),
    ),
  );
}
