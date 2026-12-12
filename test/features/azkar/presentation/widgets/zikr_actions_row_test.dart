import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_pressable.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/widgets/common/count_adjust_control.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_counter.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_actions_row.dart';

import 'azkar_widget_test_harness.dart';

void main() {
  group('ZikrActionsRow', () {
    testWidgets('shows the count hint, counter, decrement, and reset actions', (
      tester,
    ) async {
      var counts = 0;
      var decrements = 0;
      var resets = 0;

      await pumpAzkarWidget(
        tester,
        ZikrActionsRow(
          progress: const ZikrProgress(
            completedCount: 2,
            totalCount: 5,
            remaining: 3,
            isCompleted: false,
            canReset: true,
          ),
          onCountTap: () => counts++,
          onDecrement: () => decrements++,
          onReset: () => resets++,
        ),
      );

      expect(find.text(AppStrings.tapToCount), findsOneWidget);
      expect(find.byType(ZikrCounter), findsOneWidget);
      expect(find.byType(CountAdjustControl), findsOneWidget);
      expect(find.byIcon(AppIcons.minusCircle), findsOneWidget);

      await tester.tap(find.byType(ZikrCounter));
      await tester.pumpAndSettle();
      expect(counts, 1);

      await tester.tap(find.byIcon(AppIcons.minusCircle));
      await tester.pumpAndSettle();
      expect(decrements, 1);

      await tester.tap(find.byKey(const ValueKey('count_reset_button')));
      await tester.pumpAndSettle();
      expect(resets, 1);
    });

    testWidgets('disables decrement and reset when the counter is zero', (
      tester,
    ) async {
      var decrements = 0;
      var resets = 0;

      await pumpAzkarWidget(
        tester,
        ZikrActionsRow(
          progress: const ZikrProgress(
            completedCount: 0,
            totalCount: 5,
            remaining: 5,
            isCompleted: false,
            canReset: false,
          ),
          onDecrement: () => decrements++,
          onReset: () => resets++,
        ),
      );

      final decrement = tester.widget<AppIconButton>(
        find.widgetWithIcon(AppIconButton, AppIcons.minusCircle),
      );
      final reset = tester.widget<AppPressable>(
        find.byKey(const ValueKey('count_reset_button')),
      );
      expect(decrement.onPressed, isNull);
      expect(reset.onPressed, isNull);

      await tester.tap(find.byIcon(AppIcons.minusCircle));
      await tester.tap(find.byKey(const ValueKey('count_reset_button')));
      await tester.pumpAndSettle();

      expect(decrements, 0);
      expect(resets, 0);
    });
  });
}
