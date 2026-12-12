import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/widgets/overlays/app_dropdown_button.dart';

import '../../../helpers/locale_app_harness.dart';

void main() {
  group('AppDropdownButton', () {
    testWidgets('selection callback fires and value updates on item tap', (
      tester,
    ) async {
      String? changed;

      await tester.pumpWidget(
        localeApp(
          theme: AppTheme.light,
          builder: (context, child) {
            AppSize.init(context);
            return child!;
          },
          home: Scaffold(
            body: Center(
              child: _SelectionHarness(onChanged: (value) => changed = value),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('b').last);
      await tester.pumpAndSettle();

      expect(changed, 'b');
      expect(
        tester
            .widget<DropdownButton<String>>(
              find.byType(DropdownButton<String>),
            )
            .value,
        'b',
      );
      expect(find.text('b'), findsOneWidget);
    });

    testWidgets('menu follows a live theme change while open', (tester) async {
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
              body: Center(
                child: AppDropdownButton<String>(
                  value: 'a',
                  items: const [
                    DropdownMenuItem(value: 'a', child: Text('a')),
                    DropdownMenuItem(value: 'b', child: Text('b')),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();

      // The popup surface is painter-drawn, so the live-theme check reads
      // the item text color resolved through the widget tree instead.
      expect(_menuTextColor(tester, 'b'), AppColorsLight.textPrimary);

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(_menuTextColor(tester, 'b'), AppColorsDark.textPrimary);
    });
  });
}

Color? _menuTextColor(WidgetTester tester, String text) {
  final elements = tester.elementList(find.text(text));
  expect(elements, isNotEmpty);
  final colors = elements
      .map((element) => DefaultTextStyle.of(element).style.color)
      .toSet();
  expect(colors, hasLength(1));
  return colors.single;
}

class _SelectionHarness extends StatefulWidget {
  const _SelectionHarness({required this.onChanged});

  final ValueChanged<String?> onChanged;

  @override
  State<_SelectionHarness> createState() => _SelectionHarnessState();
}

class _SelectionHarnessState extends State<_SelectionHarness> {
  String _value = 'a';

  @override
  Widget build(BuildContext context) => AppDropdownButton<String>(
    value: _value,
    items: const [
      DropdownMenuItem(value: 'a', child: Text('a')),
      DropdownMenuItem(value: 'b', child: Text('b')),
    ],
    onChanged: (value) {
      setState(() => _value = value ?? 'a');
      widget.onChanged(value);
    },
  );
}
