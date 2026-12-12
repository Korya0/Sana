import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/widgets/app_divider.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';
import 'package:sana/features/azkar/domain/entities/tasbeeh_item_entity.dart';
import 'package:sana/features/azkar/presentation/widgets/common/tasbeeh_options_bottom_sheet.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('TasbeehOptionsBottomSheet', () {
    testWidgets('centers item actions with its label and adds a divider', (
      tester,
    ) async {
      final item = TasbeehItemEntity(
        id: 'item-1',
        text: 'سبحان الله',
        currentCount: 0,
        lastUsedAt: DateTime(2026),
      );
      await _open(tester, items: [item]);

      final label = find.text(item.text);
      final labelCenter = tester.getCenter(label).dy;

      expect(find.byType(AppDivider), findsWidgets);
      expect(
        tester.getCenter(find.byIcon(AppIcons.edit)).dy,
        moreOrLessEquals(labelCenter, epsilon: 0.5),
      );
      expect(
        tester.getCenter(find.byIcon(AppIcons.delete)).dy,
        moreOrLessEquals(labelCenter, epsilon: 0.5),
      );
    });

    testWidgets('empty list shows only the empty hint and no create action', (
      tester,
    ) async {
      TasbeehOptionResult? result;
      await _open(tester, onResult: (value) => result = value);

      expect(find.text(AppStrings.tasbeehListTitle), findsOneWidget);
      expect(find.text(AppStrings.tasbeehEmpty), findsOneWidget);
      expect(find.text(AppStrings.addTasbeeh), findsNothing);

      // The hint is informational; tapping it leaves the sheet open.
      await tester.tap(find.text(AppStrings.tasbeehEmpty));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.text(AppStrings.tasbeehEmpty), findsOneWidget);
    });

    testWidgets('edit and delete return the selected item id', (tester) async {
      final item = TasbeehItemEntity(
        id: 'item-1',
        text: 'سبحان الله',
        currentCount: 0,
        lastUsedAt: DateTime(2026),
      );

      TasbeehOptionResult? editResult;
      await _open(
        tester,
        items: [item],
        onResult: (value) {
          editResult = value;
        },
      );
      await tester.tap(find.byIcon(AppIcons.edit));
      await tester.pumpAndSettle();

      expect(editResult?.action, TasbeehOption.edit);
      expect(editResult?.selectedItemId, item.id);

      TasbeehOptionResult? deleteResult;
      await _open(
        tester,
        items: [item],
        onResult: (value) {
          deleteResult = value;
        },
      );
      await tester.tap(find.byIcon(AppIcons.delete));
      await tester.pumpAndSettle();

      expect(deleteResult?.action, TasbeehOption.delete);
      expect(deleteResult?.selectedItemId, item.id);
    });
  });
}

Future<void> _open(
  WidgetTester tester, {
  List<TasbeehItemEntity> items = const [],
  void Function(TasbeehOptionResult?)? onResult,
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                final result = await AppBottomSheet.show<TasbeehOptionResult>(
                  context: context,
                  child: TasbeehOptionsBottomSheet(
                    items: items,
                    selectedItemId: null,
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
