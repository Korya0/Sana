import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/core/widgets/interaction/app_pressable.dart';
import 'package:sana/features/azkar/domain/entities/zikr_entity.dart';
import 'package:sana/features/azkar/presentation/cubits/azkar/zikr_progress.dart';
import 'package:sana/features/azkar/presentation/widgets/common/zikr_badge.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_action_chip.dart';
import 'package:sana/features/azkar/presentation/widgets/zikr_list/zikr_card/zikr_item_card.dart';

void main() {
  group('ZikrItemCardContent', () {
    test('wraps each share section without a divider', () {
      expect(
        AppStrings.zikrCopyText(
          categoryTitle: 'أذكار الزواج',
          zikrText: 'اللهم بارك لهما',
          description: 'دعاء للزوجين بالخير',
        ),
        '« أذكار الزواج »\n\n'
        '« اللهم بارك لهما »\n\n'
        '« فضل الذكر: دعاء للزوجين بالخير »',
      );
    });

    test('formatted share text omits an empty virtue section', () {
      expect(
        AppStrings.zikrCopyText(
          categoryTitle: 'أذكار الزواج',
          zikrText: 'اللهم بارك لهما',
          description: '  ',
        ),
        '« أذكار الزواج »\n\n« اللهم بارك لهما »',
      );
    });

    testWidgets('reset is visible and disabled while the counter is zero', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
        completedCount: 0,
      );

      final decrement = tester.widget<AppIconButton>(
        find.widgetWithIcon(AppIconButton, AppIcons.minus),
      );
      final reset = tester.widget<AppPressable>(
        find.byKey(const ValueKey('count_reset_button')),
      );
      expect(decrement.onPressed, isNull);
      expect(reset.onPressed, isNull);
    });

    testWidgets('reset is enabled after the first repetition', (tester) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
        completedCount: 1,
      );

      final decrement = tester.widget<AppIconButton>(
        find.widgetWithIcon(AppIconButton, AppIcons.minus),
      );
      final reset = tester.widget<AppPressable>(
        find.byKey(const ValueKey('count_reset_button')),
      );
      expect(decrement.onPressed, isNotNull);
      expect(reset.onPressed, isNotNull);
    });

    testWidgets('decrement and reset actions share the same size', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
        completedCount: 1,
      );

      final decrement = tester.getSize(
        find.widgetWithIcon(AppIconButton, AppIcons.minus),
      );
      final reset = tester.getSize(
        find.byKey(const ValueKey('count_reset_button')),
      );

      expect(decrement, reset);
      expect(decrement, Size.square(AppSize.w48));
    });

    testWidgets('custom zikr shows the person+ badge', (tester) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(
          id: 2,
          text: 'ذكر مخصص',
          count: 3,
          isUserAdded: true,
        ),
        completedCount: 0,
      );

      expect(find.byType(ZikrBadge), findsOneWidget);
    });

    testWidgets('custom zikr badge is opposite the copy action', (
      tester,
    ) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(
          id: 2,
          text: 'ذكر مخصص',
          count: 3,
          isUserAdded: true,
        ),
        completedCount: 0,
      );

      final badge = tester.getRect(find.byType(ZikrBadge));
      final copyAction = tester.getRect(find.byType(ZikrActionChip));

      expect(badge.right, lessThan(copyAction.left));
    });

    testWidgets('built-in zikr does not show the badge', (tester) async {
      await _pumpCard(
        tester,
        zikr: const ZikrEntity(id: 1, text: 'سبحان الله', count: 33),
        completedCount: 0,
      );

      expect(find.byType(ZikrBadge), findsNothing);
    });

    testWidgets('long zikr text scrolls inside the card', (tester) async {
      final longText = List.filled(45, 'سبحان الله').join(' ');
      await _pumpCard(
        tester,
        zikr: ZikrEntity(id: 1, text: longText, count: 33),
        completedCount: 0,
        fontSize: 32,
      );

      final scrollable = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ZikrItemCardContent),
          matching: find.byType(Scrollable),
        ),
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));

      await tester.drag(
        find.descendant(
          of: find.byType(ZikrItemCardContent),
          matching: find.byType(Scrollable),
        ),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      expect(scrollable.position.pixels, greaterThan(0));
    });
  });
}

Future<void> _pumpCard(
  WidgetTester tester, {
  required ZikrEntity zikr,
  required int completedCount,
  double fontSize = 20,
}) async {
  tester.view.physicalSize = const Size(400, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: Scaffold(
        body: ZikrItemCardContent(
          zikr: zikr,
          progress: ZikrProgress(
            completedCount: completedCount,
            totalCount: zikr.count,
            remaining: zikr.count - completedCount,
            isCompleted: completedCount >= zikr.count,
            canReset: completedCount > 0,
          ),
          fontSize: fontSize,
          onReset: () {},
        ),
      ),
    ),
  );
}
