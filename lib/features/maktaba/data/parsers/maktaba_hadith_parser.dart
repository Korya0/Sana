import 'dart:convert';

import 'package:sana/features/maktaba/data/parsers/maktaba_parser_markers.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

/// Parses one hadith section file.
List<PassageEntity> parseMaktabaHadithSection(
  String jsonText,
  String sectionName,
) {
  final data = jsonDecode(jsonText) as Map<String, dynamic>;
  final hadiths = data['hadiths'] as List<dynamic>;
  final passages = <PassageEntity>[];
  for (final hadith in hadiths) {
    final map = hadith as Map<String, dynamic>;
    final number = map['hadithnumber'];
    final reference = number is num
        ? (number == number.toInt() ? '${number.toInt()}' : '$number')
        : '$number';
    final grades = <String>[];
    final rawGrades = map['grades'];
    if (rawGrades is List) {
      for (final grade in rawGrades) {
        if (grade is Map && grade['grade'] != null) {
          final arabized = _arabizeGrade('${grade['grade']}');
          if (arabized != null) grades.add(arabized);
        }
      }
    }
    final text = stripMaktabaMarkers('${map['text'] ?? ''}');
    passages.add(
      PassageEntity(
        section: sectionName,
        reference: reference,
        text: text,
        note: grades.isEmpty ? null : grades.join(' · '),
        normalized: normalizeMaktabaText(text),
      ),
    );
  }
  return passages;
}

final _latinLetters = RegExp(r'[A-Za-z]');

// Arabic grade wording; a grade that stays partly Latin is dropped entirely
// so no English ever reaches the reader.
String? _arabizeGrade(String grade) {
  var result = grade.trim();
  const replacements = <String, String>{
    'Sahih li-ghayrihi': 'صحيح لغيره',
    'Hasan li-ghayrihi': 'حسن لغيره',
    'Sahih': 'صحيح',
    'Hasan': 'حسن',
    "Da'if": 'ضعيف',
    'Daif': 'ضعيف',
    'Mawdu': 'موضوع',
    'Munkar': 'منكر',
    'Matruk': 'متروك',
    'Gharib': 'غريب',
  };
  for (final entry in replacements.entries) {
    result = result.replaceAll(
      RegExp(entry.key, caseSensitive: false),
      entry.value,
    );
  }
  result = result.replaceAll(maktabaSpace, ' ').trim();
  if (result.isEmpty || _latinLetters.hasMatch(result)) return null;
  return result;
}
