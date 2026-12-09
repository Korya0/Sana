import 'dart:convert';

import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

/// Parses a full Quran edition into 114 surah lists.
List<List<PassageEntity>> parseMaktabaQuran(String jsonText) {
  final data = jsonDecode(jsonText) as Map<String, dynamic>;
  final verses = data['quran'] as List<dynamic>;
  final surahs = List.generate(114, (_) => <PassageEntity>[]);
  for (final verse in verses) {
    final map = verse as Map<String, dynamic>;
    final chapter = (map['chapter'] as num).toInt();
    final number = (map['verse'] as num).toInt();
    final text = '${map['text'] ?? ''}';
    surahs[chapter - 1].add(
      PassageEntity(
        section: '$chapter',
        reference: '$chapter:$number',
        text: text,
        normalized: normalizeMaktabaText(text),
      ),
    );
  }
  return surahs;
}
