import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/views/settings_qibla_section.dart';
import 'package:sana/core/theme/app_theme.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('SettingsQiblaSection', () {
    testWidgets('tap calls onTap', (tester) async {
      var tapped = false;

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
            body: CustomScrollView(
              slivers: [SettingsQiblaSection(onTap: () => tapped = true)],
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.qiblaHeader), findsWidgets);

      await tester.tap(find.bySemanticsLabel(AppStrings.qiblaHeader));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tapped, isTrue);
    });
  });
}
