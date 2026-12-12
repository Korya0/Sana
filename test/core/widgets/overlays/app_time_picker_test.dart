import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_time_picker.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppTimePicker', () {
    testWidgets('confirm returns the chosen time', (tester) async {
      TimeOfDay? result;
      const initial = TimeOfDay(hour: 10, minute: 30);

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
            body: Builder(
              builder: (context) {
                Future<void> open() async {
                  result = await AppTimePicker.show(
                    context,
                    initialTime: initial,
                  );
                }

                return TextButton(
                  onPressed: () => unawaited(open()),
                  child: const Text('open'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('حسنًا'), findsOneWidget);

      await tester.tap(find.text('حسنًا'));
      await tester.pumpAndSettle();

      expect(result, initial);
    });
  });
}
