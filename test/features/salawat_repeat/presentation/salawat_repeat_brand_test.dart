import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/features/salawat_repeat/presentation/widgets/home/salawat_repeat_home_card.dart';

import '../../../helpers/locale_app_harness.dart';

Future<void> _pumpCard(WidgetTester tester, ThemeData theme) async {
  await tester.pumpWidget(
    localeApp(
      theme: theme,
      builder: (context, child) {
        AppSize.init(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: Scaffold(body: SalawatRepeatHomeCard(onPressed: () {})),
    ),
  );
}

void main() {
  group('SalawatRepeatBrand', () {
    testWidgets('light mode keeps the app green instead of the board gold', (
      tester,
    ) async {
      await _pumpCard(tester, AppTheme.light);

      // The entry icon reads the brand token, so it turns green with the rest
      final icon = tester.widget<Icon>(find.byIcon(AppIcons.refresh));
      expect(icon.color, AppColorsLight.iconBrand);
    });

    testWidgets('dark mode keeps the app gold', (tester) async {
      await _pumpCard(tester, AppTheme.dark);

      final icon = tester.widget<Icon>(find.byIcon(AppIcons.refresh));
      expect(icon.color, AppColorsDark.iconBrand);
    });
  });
}
