import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_constants.dart';

class ZakatDecimalInputFormatter extends TextInputFormatter {
  ZakatDecimalInputFormatter({
    this.maxIntegerDigits = AppConstants.zakatAmountMaxDigits,
    this.maxDecimalDigits = AppConstants.zakatDecimalPlaces,
  });

  final int maxIntegerDigits;
  final int maxDecimalDigits;

  static final RegExp _arabicIndicDigits = RegExp('[٠-٩]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    if (raw.isEmpty) {
      return newValue;
    }

    final normalized = _normalize(raw);
    final sanitized = _sanitize(normalized);
    if (sanitized == oldValue.text && newValue.text == oldValue.text) {
      return newValue;
    }
    if (sanitized == raw) {
      return newValue.copyWith(text: sanitized);
    }

    return TextEditingValue(
      text: sanitized,
      selection: TextSelection.collapsed(offset: sanitized.length),
    );
  }

  String _normalize(String value) {
    var normalized = value.replaceAllMapped(
      _arabicIndicDigits,
      (match) =>
          String.fromCharCode(match.group(0)!.codeUnitAt(0) - 0x0660 + 0x0030),
    );
    normalized = normalized.replaceAll('٫', '.');
    normalized = normalized.replaceAll('٬', '');
    normalized = normalized.replaceAll(',', '');
    normalized = normalized.replaceAll(RegExp(r'\s+'), '');
    return normalized;
  }

  String _sanitize(String value) {
    final buffer = StringBuffer();
    var hasDecimal = false;
    var integerDigits = 0;
    var decimalDigits = 0;

    for (var index = 0; index < value.length; index++) {
      final char = value[index];
      if (char == '.') {
        if (hasDecimal) continue;
        if (buffer.isEmpty) {
          buffer.write('0');
          integerDigits = 1;
        }
        hasDecimal = true;
        buffer.write('.');
        continue;
      }
      if (char.codeUnitAt(0) < 0x30 || char.codeUnitAt(0) > 0x39) {
        continue;
      }
      if (hasDecimal) {
        if (decimalDigits >= maxDecimalDigits) continue;
        decimalDigits++;
        buffer.write(char);
        continue;
      }
      if (integerDigits >= maxIntegerDigits) continue;
      integerDigits++;
      buffer.write(char);
    }

    var sanitized = buffer.toString();
    if (sanitized.length > 1 &&
        sanitized.startsWith('0') &&
        !sanitized.startsWith('0.')) {
      sanitized = sanitized.replaceFirst(RegExp('^0+'), '');
      if (sanitized.isEmpty || sanitized.startsWith('.')) {
        sanitized = '0$sanitized';
      }
    }

    return sanitized;
  }
}
