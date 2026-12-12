import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/core/widgets/app_section_card.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppSectionCard', () {
    testWidgets('wraps the child in an inset card with default padding', (
      tester,
    ) async {
      await _pump(tester, const AppSectionCard(child: Text('content')));

      expect(find.text('content'), findsOneWidget);

      final card = tester.widget<AppInsetCard>(find.byType(AppInsetCard));
      expect(card.padding, EdgeInsets.all(AppSize.p16));
      expect(card.width, double.infinity);
    });

    testWidgets('honours an explicit padding override', (tester) async {
      await _pump(
        tester,
        const AppSectionCard(
          padding: EdgeInsets.zero,
          child: Text('content'),
        ),
      );

      final card = tester.widget<AppInsetCard>(find.byType(AppInsetCard));
      expect(card.padding, EdgeInsets.zero);
    });
  });
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, widget) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: widget!);
    },
    home: Scaffold(body: child),
  ),
);
