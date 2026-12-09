import 'dart:convert';

import 'package:sana/features/maktaba/data/parsers/maktaba_parser_markers.dart';

/// Parses one tafsir surah into an ayah-number to text map.
Map<int, String> parseMaktabaTafsirSurah(String jsonText) {
  final rows = jsonDecode(jsonText) as List<dynamic>;
  final tafsir = <int, String>{};
  for (final row in rows) {
    final map = row as Map<String, dynamic>;
    final ayah = int.tryParse('${map['ayah']}');
    if (ayah != null) {
      tafsir[ayah] = stripMaktabaMarkers('${map['text'] ?? ''}');
    }
  }
  return tafsir;
}
