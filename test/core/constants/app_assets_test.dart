import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_assets.dart';

void main() {
  group('AppAssets', () {
    test('svg tokens point at bundled svg files', () {
      for (final path in [
        AppAssets.logoLight,
        AppAssets.logoDark,
        AppAssets.quranBackArrow,
      ]) {
        expect(path, startsWith('assets/'));
        expect(path, endsWith('.svg'));
      }
    });

    test('light and dark logos are different files', () {
      expect(AppAssets.logoLight, isNot(AppAssets.logoDark));
    });

    test('category assets follow the key-as-filename convention', () {
      expect(
        AppAssets.azkarCategories,
        'assets/json/azkar/categories.json',
      );
      expect(
        AppAssets.azkarCategory('morning'),
        'assets/json/azkar/morning.json',
      );
    });
  });
}
