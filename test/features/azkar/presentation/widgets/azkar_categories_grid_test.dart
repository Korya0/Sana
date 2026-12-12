import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_action_toolbar_container.dart';
import 'package:sana/core/widgets/app_action_toolbar_divider.dart';
import 'package:sana/features/azkar/domain/entities/azkar_category_entity.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_grid.dart';

import '../../../../helpers/locale_app_harness.dart';

void main() {
  group('AzkarCategoriesGrid', () {
    testWidgets('renders toolbar container, dividers, and category labels', (
      tester,
    ) async {
      await _pump(tester);

      expect(find.byType(AppActionToolbarContainer), findsOneWidget);
      expect(find.byType(AppActionToolbarDivider), findsNWidgets(2));
      expect(find.text('الصباح'), findsOneWidget);
      expect(find.text('المساء'), findsOneWidget);
      expect(find.text('مخصصة'), findsOneWidget);
    });

    testWidgets('fits the cell content at 360 and 320 widths', (tester) async {
      for (final width in [360.0, 320.0]) {
        await _pump(tester, width: width);
        await tester.pump(const Duration(milliseconds: 250));

        expect(tester.takeException(), isNull);
        final gridHeight = tester
            .getSize(find.byType(AzkarCategoriesGrid))
            .height;
        expect(gridHeight, greaterThan(0));
      }
    });

    testWidgets('renders updated tiles after the list is reloaded', (
      tester,
    ) async {
      await _pump(tester, categories: _categories);

      await _pump(
        tester,
        categories: _categories
            .map(
              (category) => AzkarCategoryEntity(
                key: category.key,
                title: category.title,
                cardTitle: 'جديد ${category.cardTitle}',
              ),
            )
            .toList(),
      );
      await tester.pump();

      expect(find.text('جديد الصباح'), findsOneWidget);
      expect(find.text('جديد المساء'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

const _categories = [
  AzkarCategoryEntity(
    key: 'morning',
    title: 'أذكار الصباح',
    cardTitle: 'الصباح',
  ),
  AzkarCategoryEntity(
    key: 'evening',
    title: 'أذكار المساء',
    cardTitle: 'المساء',
  ),
  AzkarCategoryEntity(
    key: 'custom',
    title: 'مخصصة',
    cardTitle: 'مخصصة',
  ),
];

Future<void> _pump(
  WidgetTester tester, {
  double width = 390,
  List<AzkarCategoryEntity> categories = _categories,
}) async {
  tester.view.physicalSize = Size(width, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    localeApp(
      theme: AppTheme.light,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      home: Scaffold(
        body: SingleChildScrollView(
          child: AzkarCategoriesGrid(
            key: const ValueKey('grid'),
            categories: categories,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
