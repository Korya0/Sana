import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/features/zakat/presentation/utils/zakat_input_formatters.dart';

void main() {
  group('ZakatDecimalInputFormatter', () {
    test('normalizes Arabic-Indic digits', () {
      expect(_format('١٢٣٤', ZakatDecimalInputFormatter()).text, '1234');
    });

    test('removes thousands separators and spaces', () {
      expect(_format('1,234', ZakatDecimalInputFormatter()).text, '1234');
      expect(_format('١٬٢٣٤', ZakatDecimalInputFormatter()).text, '1234');
      expect(_format('1 234', ZakatDecimalInputFormatter()).text, '1234');
    });

    test('accepts one decimal separator and normalizes Arabic separator', () {
      expect(_format('12.5', ZakatDecimalInputFormatter()).text, '12.5');
      expect(_format('١٢٫٥', ZakatDecimalInputFormatter()).text, '12.5');
    });

    test('keeps only two decimal digits', () {
      expect(_format('12.345', ZakatDecimalInputFormatter()).text, '12.34');
    });

    test('rejects a second decimal separator', () {
      expect(_format('1.2.3', ZakatDecimalInputFormatter()).text, '1.23');
    });

    test('filters letters and unsupported characters', () {
      expect(_format('1a2b3', ZakatDecimalInputFormatter()).text, '123');
      expect(_format('abc', ZakatDecimalInputFormatter()).text, '');
    });

    test('enforces the default maximum integer digits', () {
      final input = '1' * (AppConstants.zakatAmountMaxDigits + 3);
      final result = _format(input, ZakatDecimalInputFormatter()).text;

      expect(result.length, AppConstants.zakatAmountMaxDigits);
    });

    test('supports a custom maximum integer digits', () {
      final formatter = ZakatDecimalInputFormatter(maxIntegerDigits: 4);

      expect(_format('12345', formatter).text, '1234');
    });

    test('places the caret at the end on replacement', () {
      final formatter = ZakatDecimalInputFormatter();
      const oldValue = TextEditingValue.empty;
      const newValue = TextEditingValue(
        text: '١٬٢٣٤',
        selection: TextSelection.collapsed(offset: 5),
      );

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '1234');
      expect(result.selection.baseOffset, 4);
    });
  });
}

TextEditingValue _format(String text, TextInputFormatter formatter) {
  const oldValue = TextEditingValue.empty;
  final newValue = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
  return formatter.formatEditUpdate(oldValue, newValue);
}
