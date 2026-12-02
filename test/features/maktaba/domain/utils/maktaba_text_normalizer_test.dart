import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

void main() {
  group('normalizeMaktabaText', () {
    test('removes diacritics and unifies letters', () {
      expect(
        normalizeMaktabaText('الإِسْلَامِيَّةُ'),
        'الاسلاميه',
      );
    });

    test('folds alef, ya, ta-marbuta, waw and ya-hamza', () {
      expect(normalizeMaktabaText('أإآٱ'), 'اااا');
      expect(normalizeMaktabaText('ى'), 'ي');
      expect(normalizeMaktabaText('ة'), 'ه');
      expect(normalizeMaktabaText('ؤ'), 'و');
      expect(normalizeMaktabaText('ئ'), 'ي');
    });

    test('lowercases latin text', () {
      expect(normalizeMaktabaText('Al-Bukhari'), 'al-bukhari');
    });
  });

  group('maktabaSearchTokens', () {
    test('splits and normalizes a query', () {
      expect(
        maktabaSearchTokens('  تفسير   ابن كثير '),
        <String>['تفسير', 'ابن', 'كثير'],
      );
    });

    test('returns no tokens for blank input', () {
      expect(maktabaSearchTokens('   '), isEmpty);
    });
  });

  group('matchesAllMaktabaTokens', () {
    test('requires every token', () {
      expect(
        matchesAllMaktabaTokens('تفسير ابن كثير', ['تفسير', 'كثير']),
        isTrue,
      );
      expect(
        matchesAllMaktabaTokens('تفسير ابن كثير', ['تفسير', 'بخاري']),
        isFalse,
      );
    });

    test('matches when there are no tokens', () {
      expect(matchesAllMaktabaTokens('anything', const []), isTrue);
    });
  });
}
