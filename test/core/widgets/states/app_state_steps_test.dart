import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/states/app_state_steps.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppStateSteps', () {
    testWidgets('renders step numbers and texts', (tester) async {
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
          home: const Scaffold(
            body: SizedBox(
              width: 300,
              child: AppStateSteps(
                steps: ['الخطوة الأولى', 'الخطوة الثانية', 'الخطوة الثالثة'],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('الخطوة الأولى'), findsOneWidget);
      expect(find.text('الخطوة الثانية'), findsOneWidget);
      expect(find.text('الخطوة الثالثة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
