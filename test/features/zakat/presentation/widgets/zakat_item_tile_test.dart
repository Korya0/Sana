import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_item_tile.dart';
import 'package:sana/features/zakat/presentation/widgets/zakat_items_grid.dart';

import 'zakat_widget_harness.dart';

void main() {
  testWidgets('shows fallback value and triggers tap', (tester) async {
    var tapped = false;

    await pumpZakatWidget(
      tester,
      SizedBox(
        width: 180,
        child: ZakatItemTile(
          title: AppStrings.zakatCash,
          value: null,
          isActive: false,
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.text(AppStrings.zakatAdd), findsOneWidget);

    await tester.tap(find.text(AppStrings.zakatCash));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('renders long value with no overflow at 320 and 1.5', (
    tester,
  ) async {
    await pumpZakatWidget(
      tester,
      SizedBox(
        width: 160,
        child: ZakatItemTile(
          title: AppStrings.zakatTradeGoods,
          value: '123,456,789 ج.م',
          isActive: true,
          onTap: () {},
        ),
      ),
      size: const Size(320, 640),
      textScale: 1.5,
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('123,456,789'), findsOneWidget);
  });

  testWidgets('grid uses expected columns at different widths', (tester) async {
    Future<void> pumpGrid(double width, int expectedColumns) async {
      await pumpZakatWidget(
        tester,
        SizedBox(
          width: width,
          child: ZakatItemsGrid(
            tiles: List.generate(
              6,
              (index) => ZakatItemTile(
                title: 'T$index',
                value: '$index',
                isActive: index.isEven,
                onTap: () {},
              ),
            ),
          ),
        ),
        size: Size(width, 900),
      );

      final rows = tester.widgetList<Row>(find.byType(Row)).where((row) {
        return row.crossAxisAlignment == CrossAxisAlignment.stretch;
      }).toList();
      expect(rows, isNotEmpty);
      expect(rows.first.children.whereType<Expanded>().length, expectedColumns);
    }

    await pumpGrid(320, 2);
    await pumpGrid(400, 2);
    await pumpGrid(700, 2);
  });
}