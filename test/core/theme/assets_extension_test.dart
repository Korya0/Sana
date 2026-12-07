import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_assets.dart';
import 'package:sana/core/theme/extensions/assets_extension.dart';

void main() {
  Future<BuildContext> pumpWith(WidgetTester tester, ThemeData theme) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Builder(
          builder: (context) => const SizedBox(),
        ),
      ),
    );
    return tester.element(find.byType(SizedBox));
  }

  testWidgets('resolves the light logo in the light theme', (tester) async {
    final context = await pumpWith(tester, ThemeData.light());

    expect(context.image.logo, AppAssets.logoLight);
  });

  testWidgets('resolves the dark logo in the dark theme', (tester) async {
    final context = await pumpWith(tester, ThemeData.dark());

    expect(context.image.logo, AppAssets.logoDark);
  });
}
