import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_number_formatter.dart';

void main() {
  group('ZakatNumberFormatter', () {
    group('amount', () {
      test('formats whole numbers with grouping', () {
        expect(ZakatNumberFormatter.amount(0), '0');
        expect(ZakatNumberFormatter.amount(2.5), '3');
        expect(ZakatNumberFormatter.amount(1000), '1,000');
        expect(ZakatNumberFormatter.amount(1234567), '1,234,567');
      });
    });

    group('withCurrency', () {
      test('appends the zakat currency', () {
        expect(
          ZakatNumberFormatter.withCurrency(1234),
          '1,234 ${AppStrings.zakatCurrency}',
        );
      });
    });

    group('price', () {
      test('formats prices below 100 with up to two decimals', () {
        expect(ZakatNumberFormatter.price(99.999), '100');
        expect(ZakatNumberFormatter.price(12.5), '12.5');
        expect(ZakatNumberFormatter.price(12), '12');
      });

      test('formats prices at or above 100 as whole numbers', () {
        expect(ZakatNumberFormatter.price(100.0), '100');
        expect(ZakatNumberFormatter.price(100.5), '101');
        expect(ZakatNumberFormatter.price(7860.75), '7861');
      });
    });

    group('kg', () {
      test('formats kilograms with up to two decimals and trims zeros', () {
        expect(ZakatNumberFormatter.kg(0), '0');
        expect(ZakatNumberFormatter.kg(1), '1');
        expect(ZakatNumberFormatter.kg(1.5), '1.5');
        expect(ZakatNumberFormatter.kg(1.25), '1.25');
        expect(ZakatNumberFormatter.kg(612.0), '612');
      });
    });

    group('date', () {
      test('formats dates as dd/MM/yyyy', () {
        expect(ZakatNumberFormatter.date(DateTime(2026, 12, 1)), '01/12/2026');
        expect(ZakatNumberFormatter.date(DateTime(2026, 1, 9)), '09/01/2026');
      });
    });
  });
}
