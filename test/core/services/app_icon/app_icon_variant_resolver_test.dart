import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/utils/app_icon_variant_resolver.dart';

void main() {
  group('AppIconVariantResolver', () {
    test('light mode always resolves to the light variant', () {
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.light,
          deviceBrightness: Brightness.dark,
        ),
        AppIconVariant.light,
      );
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.light,
          deviceBrightness: Brightness.light,
        ),
        AppIconVariant.light,
      );
    });

    test('dark mode always resolves to the dark variant', () {
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.dark,
          deviceBrightness: Brightness.light,
        ),
        AppIconVariant.dark,
      );
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.dark,
          deviceBrightness: Brightness.dark,
        ),
        AppIconVariant.dark,
      );
    });

    test('system mode follows the device brightness', () {
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.system,
          deviceBrightness: Brightness.dark,
        ),
        AppIconVariant.dark,
      );
      expect(
        AppIconVariantResolver.resolve(
          mode: ThemeMode.system,
          deviceBrightness: Brightness.light,
        ),
        AppIconVariant.light,
      );
    });
  });
}
