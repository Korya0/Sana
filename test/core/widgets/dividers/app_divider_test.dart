import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_divider.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppDivider', () {
    testWidgets('renders one theme-coloured line spanning the width', (
      tester,
    ) async {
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
            body: SizedBox(width: 240, child: AppDivider()),
          ),
        ),
      );

      expect(find.byType(Divider), findsOneWidget);

      final divider = tester.widget<Divider>(find.byType(Divider));
      final context = tester.element(find.byType(AppDivider));
      expect(divider.color, context.color.dividerColor);

      final size = tester.getSize(find.byType(Divider));
      expect(size.width, closeTo(240, 0.5));
      expect(size.height, closeTo(AppSize.dividerThickness, 0.01));
    });
  });
}
