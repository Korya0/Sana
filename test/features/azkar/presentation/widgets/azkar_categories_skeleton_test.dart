import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/widgets/toolbars/app_action_toolbar.dart';
import 'package:sana/features/azkar/presentation/widgets/azkar_tasbeeh_home/azkar/azkar_categories_skeleton.dart';

import 'azkar_widget_test_harness.dart';

void main() {
  testWidgets('renders 24 placeholder cells inside toolbar container', (
    tester,
  ) async {
    await pumpAzkarWidget(
      tester,
      const SingleChildScrollView(child: AzkarCategoriesSkeleton()),
      size: const Size(400, 1400),
      settle: false,
    );
    await tester.pump();

    expect(find.byType(AzkarCategoriesSkeleton), findsOneWidget);
    expect(find.byType(AppActionToolbarContainer), findsOneWidget);
    // 8 rows * 2 column dividers + 7 row dividers = 23 dividers.
    expect(find.byType(AppActionToolbarDivider), findsNWidgets(23));
    // Each of the 24 cells has 2 label bar placeholders.
    expect(
      find.byType(FractionallySizedBox),
      findsNWidgets(AppConstants.azkarCategorySkeletonCount * 2),
    );
  });
}
