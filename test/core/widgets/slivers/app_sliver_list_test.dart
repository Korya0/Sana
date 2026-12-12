import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/slivers/app_sliver_list.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppSliverList', () {
    testWidgets('renders its items inside a CustomScrollView', (tester) async {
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
            body: CustomScrollView(
              slivers: [
                AppSliverList(
                  itemCount: 3,
                  itemBuilder: (context, index) => Text('item $index'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppSliverList), findsOneWidget);
      expect(find.text('item 0'), findsOneWidget);
      expect(find.text('item 1'), findsOneWidget);
      expect(find.text('item 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
