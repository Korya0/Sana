import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/states/app_state_strip.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppStateStrip', () {
    testWidgets('renders the message and fires retry on tap', (tester) async {
      var retried = false;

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
            body: AppStateStrip(
              message: AppStrings.tasbeehLoadError,
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.tasbeehLoadError), findsOneWidget);

      await tester.tap(find.byType(AppStateStrip));
      await tester.pump(const Duration(milliseconds: 200));
      expect(retried, isTrue);
    });
  });
}
