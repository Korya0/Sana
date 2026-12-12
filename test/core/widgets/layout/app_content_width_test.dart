import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/widgets/layout/app_content_width.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppContentWidth', () {
    testWidgets('fills the available width on a narrow surface', (
      tester,
    ) async {
      await _pump(tester, const Size(360, 640));

      final size = tester.getSize(find.byKey(const ValueKey('content')));
      expect(size.width, closeTo(360, 0.01));
    });

    testWidgets('caps at the content width and centers on a wide surface', (
      tester,
    ) async {
      await _pump(tester, const Size(900, 1200));

      final size = tester.getSize(find.byKey(const ValueKey('content')));
      expect(size.width, closeTo(AppSize.w640, 0.01));

      final offset = tester.getTopLeft(find.byKey(const ValueKey('content')));
      expect(offset.dx, closeTo((900 - AppSize.w640) / 2, 0.01));
    });

    testWidgets('shrink-wraps its height', (tester) async {
      await _pump(tester, const Size(900, 1200));

      final size = tester.getSize(find.byKey(const ValueKey('content')));
      expect(size.height, closeTo(24, 0.01));
    });
  });
}

Future<void> _pump(WidgetTester tester, Size surface) async {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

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
        body: AppContentWidth(
          child: SizedBox(key: ValueKey('content'), height: 24),
        ),
      ),
    ),
  );
}
