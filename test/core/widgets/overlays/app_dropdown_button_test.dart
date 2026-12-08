import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/app_theme.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';
import 'package:sana/core/widgets/overlays/app_dropdown_button.dart';

void main() {
  testWidgets('menu follows a live theme change while open', (tester) async {
    final mode = ValueNotifier(ThemeMode.light);
    addTearDown(mode.dispose);

    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: mode,
        builder: (context, value, child) => MaterialApp(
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

    expect(_menuTextColor(tester, 'b'), AppColorsLight.textPrimary);
    expect(
      _menuSurfaceColor(tester),
      AppColorsLight.secondaryScaffoldBackgroundColor,
    );

    mode.value = ThemeMode.dark;
    await tester.pumpAndSettle();

    expect(_menuTextColor(tester, 'b'), AppColorsDark.textPrimary);
    expect(
      _menuSurfaceColor(tester),
      AppColorsDark.secondaryScaffoldBackgroundColor,
    );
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

Color? _menuSurfaceColor(WidgetTester tester) {
  final menuPaint = tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .firstWhere(
        (paint) =>
            paint.painter?.runtimeType.toString() == '_DropdownMenuPainter',
      );
  // The menu painter is framework-private, so its color is read dynamically.
  return (menuPaint.painter! as dynamic).color as Color?;
}
