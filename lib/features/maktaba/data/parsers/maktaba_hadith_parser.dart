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
        if (grade is Map &&
            grade['grade'] != null &&
            '${grade['grade']}'.isNotEmpty) {
          final who = grade['name'] != null ? '${grade['name']}: ' : '';
          grades.add('$who${grade['grade']}');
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
