import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/widgets/overlays/custom_confirmation_dialog.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('CustomConfirmationDialog', () {
    testWidgets('keeps its surface in sync with a live theme change', (
      tester,
    ) async {
      final mode = ValueNotifier(ThemeMode.light);
      addTearDown(mode.dispose);

      await tester.pumpWidget(
        ValueListenableBuilder<ThemeMode>(
          valueListenable: mode,
          builder: (context, value, child) => localeApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: value,
            builder: (context, child) {
              AppSize.init(context);
              return child!;
            },
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => CustomConfirmationDialog.show(
                    context: context,
                    title: 'title',
                    message: 'message',
                    confirmText: 'confirm',
                    cancelText: 'cancel',
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
        AppColorsLight.secondaryScaffoldBackgroundColor,
      );

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(
        tester.widget<Dialog>(find.byType(Dialog)).backgroundColor,
        AppColorsDark.secondaryScaffoldBackgroundColor,
      );
    });

    Future<void> pumpDialogOpener(
      WidgetTester tester, {
      required void Function(bool?) onResult,
    }) async {
      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return child!;
          },
          home: Scaffold(
            body: Builder(
              builder: (context) {
                Future<void> open() async {
                  final result = await CustomConfirmationDialog.show(
                    context: context,
                    title: 'title',
                    message: 'message',
                    confirmText: 'confirm',
                    cancelText: 'cancel',
                  );
                  onResult(result);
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
    }

    testWidgets('returns true when confirmed', (tester) async {
      bool? result;
      await pumpDialogOpener(tester, onResult: (value) => result = value);

      expect(find.text('message'), findsOneWidget);
      await tester.tap(find.text('confirm'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('returns false when cancelled', (tester) async {
      bool? result;
      await pumpDialogOpener(tester, onResult: (value) => result = value);

      await tester.tap(find.text('cancel'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
      expect(find.byType(Dialog), findsNothing);
    });
  });
}
