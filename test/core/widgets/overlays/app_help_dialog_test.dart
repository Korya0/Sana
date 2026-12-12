import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/overlays/app_help_dialog.dart';
import 'package:sana/core/widgets/overlays/app_help_page.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppHelpDialog', () {
    testWidgets('next control changes the page text', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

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

    testWidgets('a long step text scrolls inside its box on a small surface', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final longText = List.filled(12, 'خطوة مساعدة طويلة جداً ').join();
      await _pumpDialog(
        tester,
        pages: [
          AppHelpPage(
            stepText: longText,
            illustration: const SizedBox.shrink(),
          ),
        ],
      );
      await tester.pumpAndSettle();

      // The step text is bounded and scrolls internally instead of
      // overflowing the dialog.
      expect(find.text(longText), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('many pages keep the dots row bounded on a narrow surface', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpDialog(
        tester,
        pages: [
          for (var i = 0; i < 15; i++)
            AppHelpPage(
              stepText: 'step $i',
              illustration: const SizedBox.shrink(),
            ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('step 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

Future<void> _pumpDialog(
  WidgetTester tester, {
  required List<AppHelpPage> pages,
}) => tester.pumpWidget(
  localeApp(
    theme: AppTheme.light,
    builder: (context, child) {
      AppSize.init(context);
      return Directionality(textDirection: TextDirection.rtl, child: child!);
    },
    home: Scaffold(
      body: AppHelpDialog(title: 'help title', pages: pages),
    ),
  ),
);
