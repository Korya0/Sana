final maktabaPageReference = RegExp(r'PageV(\d+)P(\d+)');
final maktabaHeading = RegExp(r'^#{3,}\s*[|$]+\s*(.*)$');
final maktabaLineStart = RegExp(r'^(#+|~~)\s*');
final maktabaMsNumber = RegExp(r'\bms\d+\b');
final maktabaOpenitiMarker = RegExp(
  r'\b(?:AUT|MATN|HUKM|PARATEXT|NOTMATCH|MATCH|CHECK|BIO|COL|END|ARC|CMT|TRNSL|EDITOR)\b',
);
final maktabaOpenitiTag = RegExp(r'@[A-Za-z]+@\d*@?|@[A-Za-z]+\d+');
final maktabaMarkdownImage = RegExp(r'!\[[^\]]*\]\([^)]*\)');
final maktabaMarkdownLink = RegExp(r'\[([^\]]*)\]\([^)]*\)');
final maktabaUrl = RegExp(r'https?://\S+|www\.\S+', caseSensitive: false);
final maktabaMarkupChars = RegExp(r'[~|*#<>{}\[\]\\^$%&`_]');
final maktabaLatinWord = RegExp(r'[A-Za-z]+');
final maktabaSpace = RegExp(r'\s+');
final maktabaNumberingOnly = RegExp(r'[\d\s\-\.:،]');

// Removes source markup that must never reach the reader as text.
String stripMaktabaMarkers(String value) => value
    .replaceAll(maktabaMarkdownImage, ' ')
    .replaceAllMapped(
      maktabaMarkdownLink,
      (match) => ' ${match.group(1) ?? ''} ',
    )
    .replaceAll(maktabaPageReference, ' ')
    .replaceAll(maktabaUrl, ' ')
    .replaceAll(maktabaOpenitiTag, ' ')
    .replaceAll(maktabaMsNumber, ' ')
    .replaceAll(maktabaOpenitiMarker, ' ')
    .replaceAll(maktabaLatinWord, ' ')
    .replaceAll(maktabaMarkupChars, ' ')
    .replaceAll(maktabaSpace, ' ')
    .trim();

// Strips the leading line marker, then any inline markup.
String cleanMaktabaLine(String value) =>
    stripMaktabaMarkers(value.replaceFirst(maktabaLineStart, ''));
