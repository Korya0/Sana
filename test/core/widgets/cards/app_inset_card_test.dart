import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_inset_card.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppInsetCard', () {
    testWidgets('renders its child inside the card surface', (tester) async {
      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              AppSize.init(context);
              return const Scaffold(
                body: AppInsetCard(
                  width: 240,
                  child: Text('محتوى البطاقة'),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppInsetCard), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppInsetCard),
          matching: find.text('محتوى البطاقة'),
        ),
        findsOneWidget,
      );

      final cardSize = tester.getSize(find.byType(AppInsetCard));
      final textSize = tester.getSize(find.text('محتوى البطاقة'));
      expect(cardSize.width, closeTo(240, 0.5));
      expect(cardSize.height, greaterThan(textSize.height));
    });
  });
}
