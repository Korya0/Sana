import 'package:sana/core/constants/app_strings.dart';

class ZakatNumberFormatter {
  const ZakatNumberFormatter._();

  static String amount(num value) {
    final rounded = value.round();
    final sign = rounded < 0 ? '-' : '';
    final digits = rounded.abs().toString();
    return '$sign${_groupDigits(digits)}';
  }

  static String withCurrency(num value) =>
      '${amount(value)} ${AppStrings.zakatCurrency}';

  static String price(num value) {
    final absolute = value.abs();
    final formatted = absolute < 100
        ? absolute.toStringAsFixed(2)
        : absolute.round().toString();
    final trimmed = _trimTrailingZeros(formatted);
    return value < 0 ? '-$trimmed' : trimmed;
  }

  static String kg(num value) {
    final formatted = value.abs().toStringAsFixed(2);
    final trimmed = _trimTrailingZeros(formatted);
    return value < 0 ? '-$trimmed' : trimmed;
  }

  static String date(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    final year = value.year.toString().padLeft(4, '0');
    return '$day/$month/$year';
  }

  static String plain(num value) {
    if (value == 0) return '';
    final doubleValue = value.toDouble();
    if (doubleValue == doubleValue.roundToDouble()) {
      return doubleValue.toInt().toString();
    }
    var text = doubleValue.toString();
    if (text.contains('.')) {
      text = text.replaceAll(RegExp(r'0+$'), '');
      text = text.replaceAll(RegExp(r'\.$'), '');
    }
    return text;
  }

  static String _groupDigits(String digits) {
    final buffer = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      final positionFromEnd = digits.length - index;
      buffer.write(digits[index]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  static String _trimTrailingZeros(String value) {
    if (!value.contains('.')) return value;
    var trimmed = value;
    while (trimmed.endsWith('0')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (trimmed.endsWith('.')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
