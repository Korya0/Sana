import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_help_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_page.dart';

void main() {
  group('AppHelpDialog', () {
    testWidgets('next control changes the page text', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child!,
            );
          },
          home: const Scaffold(
            body: AppHelpDialog(
              title: 'help title',
              pages: [
                AppHelpPage(
                  stepText: 'first step text',
                  illustration: SizedBox.shrink(),
                ),
                AppHelpPage(
                  stepText: 'second step text',
                  illustration: SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('help title'), findsOneWidget);
      expect(find.text('first step text'), findsOneWidget);

      await tester.tap(find.text(AppStrings.next));
      await tester.pumpAndSettle();

      expect(find.text('second step text'), findsOneWidget);
      expect(find.text('first step text'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
