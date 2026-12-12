import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/router/views/settings_appearance_section.dart';
import 'package:sana/core/theme/app_theme.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('SettingsAppearanceSection', () {
    testWidgets('dropdown change calls onChanged with the mode', (
      tester,
    ) async {
      ThemeMode? changed;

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
              slivers: [
                SettingsAppearanceSection(
                  mode: ThemeMode.system,
                  onChanged: (mode) => changed = mode,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text(AppStrings.generalAppearance), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<ThemeMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.themeDark).last);
      await tester.pumpAndSettle();

      expect(changed, ThemeMode.dark);
    });
  });
}
