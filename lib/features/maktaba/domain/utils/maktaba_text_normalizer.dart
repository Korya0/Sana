final _tashkeel = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭ࣓-ࣿـ]');
final _alef = RegExp('[إأآٱ]');
final _wordGap = RegExp(r'\s+');

/// Removes diacritics and unifies alef/ya/ta-marbuta for search.
String normalizeMaktabaText(String value) => value
    .replaceAll(_tashkeel, '')
    .replaceAll(_alef, 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll('ؤ', 'و')
    .replaceAll('ئ', 'ي')
    .toLowerCase();

/// Splits a query into normalized search tokens.
List<String> maktabaSearchTokens(String query) => normalizeMaktabaText(
  query.trim(),
).split(_wordGap).where((token) => token.isNotEmpty).toList();

/// True when every token appears in the normalized haystack.
bool matchesAllMaktabaTokens(String haystack, List<String> tokens) =>
    tokens.every(haystack.contains);
