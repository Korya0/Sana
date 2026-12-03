class ZakatAmountParser {
  // Creates parser
  const ZakatAmountParser();

  static final RegExp _arabicIndicDigits = RegExp('[٠-٩]');
  static final RegExp _validNumber = RegExp(r'^\d+(?:\.\d+)?$');

  // Normalizes digits
  String normalizeDigits(String raw) {
    var value = raw;
    value = value.replaceAllMapped(
      _arabicIndicDigits,
      (match) =>
          String.fromCharCode(match.group(0)!.codeUnitAt(0) - 0x0660 + 0x0030),
    );
    value = value.replaceAll('٫', '.');
    value = value.replaceAll('٬', '');
    value = value.replaceAll(',', '');
    value = value.replaceAll(RegExp(r'\s+'), '');
    return value;
  }

  // Parses amount
  double? parse(String raw) {
    if (raw.trim().isEmpty) return 0;
    final normalized = normalizeDigits(raw);
    if (normalized.isEmpty) return 0;
    if (!_validNumber.hasMatch(normalized)) return null;
    return double.tryParse(normalized);
  }
}
