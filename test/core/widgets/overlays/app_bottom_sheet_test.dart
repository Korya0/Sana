import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/overlays/app_bottom_sheet.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppBottomSheet', () {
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
                  onPressed: () => AppBottomSheet.show<void>(
                    context: context,
                    child: const SizedBox(height: 120),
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
        _sheetBackgrounds(tester),
        contains(AppColorsLight.secondaryScaffoldBackgroundColor),
      );

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(
        _sheetBackgrounds(tester),
        contains(AppColorsDark.secondaryScaffoldBackgroundColor),
      );
    });

    testWidgets('returns the typed result when content pops with a value', (
      tester,
    ) async {
      String? result;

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
                  result = await AppBottomSheet.show<String>(
                    context: context,
                    child: Builder(
                      builder: (sheetContext) => TextButton(
                        onPressed: () => sheetContext.popOnce('sheet-result'),
                        child: const Text('pop result'),
                      ),
                    ),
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
      expect(find.text('pop result'), findsOneWidget);

      await tester.tap(find.text('pop result'));
      await tester.pumpAndSettle();

      expect(result, 'sheet-result');
      expect(find.text('pop result'), findsNothing);
    });
  });
}

Iterable<Color?> _sheetBackgrounds(WidgetTester tester) => tester
    .widgetList<Material>(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(Material),
      ),
    )
    .map((material) => material.color);
