import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/zakat/domain/validators/zakat_amount_parser.dart';

void main() {
  group('ZakatAmountParser', () {
    const parser = ZakatAmountParser();

    test('parses supported formats', () {
      expect(parser.parse('123'), 123);
      expect(parser.parse('١٢٣'), 123);
      expect(parser.parse('1,234.56'), 1234.56);
      expect(parser.parse('١٬٢٣٤٫٥٦'), 1234.56);
    });

    test('handles empty and invalid input', () {
      expect(parser.parse(''), 0);
      expect(parser.parse('  '), 0);
      expect(parser.parse('abc'), isNull);
      expect(parser.parse('1.2.3'), isNull);
      expect(parser.parse('-5'), isNull);
    });
  });
}
