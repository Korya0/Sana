import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/context_extension.dart';

import '../../helpers/locale_app_harness.dart';

void main() {
  group('AppSize scaling', () {
    Future<double> pumpScaledP16(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      double? scaled;
      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (context) {
              AppSize.init(context);
              scaled = AppSize.p16;
              return const SizedBox();
            },
          ),
        ),
      );
      return scaled!;
    }

    testWidgets('uses the unscaled value at the 375 reference width', (
      tester,
    ) async {
      expect(await pumpScaledP16(tester, const Size(375, 800)), 16);
    });

    testWidgets('clamps scaling at 0.8 below the reference width', (
      tester,
    ) async {
      expect(await pumpScaledP16(tester, const Size(200, 800)), 16 * 0.8);
    });

    testWidgets('clamps scaling at 1.3 above the reference width', (
      tester,
    ) async {
      expect(await pumpScaledP16(tester, const Size(750, 900)), 16 * 1.3);
    });
  });

  group('ContextExtension layout helpers', () {
    Future<BuildContext> pumpContext(
      WidgetTester tester, {
      Size size = const Size(400, 800),
      double topPadding = 24,
      double bottomInset = 200,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      late BuildContext captured;
      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              devicePixelRatio: 1,
              padding: EdgeInsets.only(top: topPadding),
              viewInsets: EdgeInsets.only(bottom: bottomInset),
            ),
            child: Builder(
              builder: (context) {
                AppSize.init(context);
                captured = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return captured;
    }

    testWidgets('reports keyboard height and app bar inset', (tester) async {
      final context = await pumpContext(tester);

      expect(context.keyboardHeight, 200);
      expect(context.appBarInset, kToolbarHeight + 24);
    });

    testWidgets('derives sheet ceilings from the viewport', (tester) async {
      final context = await pumpContext(tester);

      expect(context.maxSheetHeight, 800 - (kToolbarHeight + 24) - 200);
      expect(
        context.maxSheetBodyHeight,
        context.maxSheetHeight - AppSize.h150,
      );
    });

    testWidgets('clamps sheet ceilings at zero when insets overflow', (
      tester,
    ) async {
      final context = await pumpContext(tester, bottomInset: 5000);

      expect(context.maxSheetHeight, 0);
      expect(context.maxSheetBodyHeight, 0);
    });

    testWidgets('textBlockMinHeight adds scaled lines, padding and border', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      late BuildContext context;
      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          home: Builder(
            builder: (builderContext) {
              AppSize.init(builderContext);
              context = builderContext;
              return const SizedBox();
            },
          ),
        ),
      );

      const style = TextStyle(fontSize: 20, height: 1.5);
      // 20 * 1.5 * 2 lines + p16 (16 at 375) + borderWidth (1) * 2 sides.
      expect(context.textBlockMinHeight(style), 60 + 16 + 2);
      expect(context.textBlockMinHeight(style, lines: 1), 30 + 16 + 2);

      const unheighted = TextStyle(fontSize: 20);
      expect(context.textBlockMinHeight(unheighted), 40 + 16 + 2);
    });
  });
}
