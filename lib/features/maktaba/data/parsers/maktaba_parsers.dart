import 'dart:convert';

import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/book_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

final _pageReference = RegExp(r'PageV(\d+)P(\d+)');
final _heading = RegExp(r'^#{3}\s*\|+\s*(.*)$');
final _lineStart = RegExp(r'^(#|~~)\s*');
final _msNumber = RegExp(r'\bms\d+\b');
final _space = RegExp(r'\s+');
final _numberingOnly = RegExp(r'[\d\s\-\.:،]');

// Builds the OpenITI repository path from a catalog URI
String maktabaOpenitiPath(String uri) {
  final parts = uri.split('.');
  if (parts.length < 2) return uri;
  return 'data/${parts[0]}/${parts[0]}.${parts[1]}/$uri';
}

/// Parses the bundled OpenITI catalog rows.
List<BookEntity> parseMaktabaCatalog(String jsonText) {
  final rows = jsonDecode(jsonText) as List<dynamic>;
  final books = <BookEntity>[];
  for (final row in rows) {
    final values = row as List<dynamic>;
    final uri = '${values[0]}';
    final title = '${values[1] ?? ''}';
    final author = '${values[2] ?? ''}';
    books.add(
      BookEntity(
        id: uri,
        title: title,
        author: author,
        categoryKey: '${values[5] ?? ''}',
        kind: BookKind.openiti,
        reference: maktabaOpenitiPath(uri),
        source: 'OpenITI',
        license: 'CC BY-NC-SA 4.0 (غير تجاري)',
        sizeKb: (values[4] as num?)?.toInt() ?? 0,
        authorDeathYear: (values[3] as num?)?.toInt() ?? 0,
        isShia: (values[6] as num?)?.toInt() == 1,
        normalized: normalizeMaktabaText('$title $author'),
      ),
    );
  }
  return books;
}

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

/// Parses one tafsir surah into an ayah-number to text map.
Map<int, String> parseMaktabaTafsirSurah(String jsonText) {
  final rows = jsonDecode(jsonText) as List<dynamic>;
  final tafsir = <int, String>{};
  for (final row in rows) {
    final map = row as Map<String, dynamic>;
    final ayah = int.tryParse('${map['ayah']}');
    if (ayah != null) tafsir[ayah] = '${map['text'] ?? ''}';
  }
  return tafsir;
}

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
    final text = '${map['text'] ?? ''}';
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

// Builds the section summary shared by the book parsers
ParsedBookEntity _finishPassages(List<PassageEntity> passages) {
  final counts = <String, int>{};
  for (final passage in passages) {
    counts[passage.section] = (counts[passage.section] ?? 0) + 1;
  }
  return ParsedBookEntity(
    passages: passages,
    sections: [
      for (final entry in counts.entries)
        BookSectionEntity(name: entry.key, count: entry.value),
    ],
  );
}

String _cleanLine(String value) => value.replaceFirst(_lineStart, '').trim();

/// Parses an OpenITI mARkdown file into pages and chapters.
ParsedBookEntity parseMaktabaOpeniti(String text) {
  final lines = const LineSplitter().convert(text);
  final passages = <PassageEntity>[];
  final buffer = <String>[];
  var section = '';
  var volume = 1;
  var page = 1;
  var started = false;
  var wantsTitle = false;

  void flush() {
    final merged = buffer
        .join(' ')
        .replaceAll(_msNumber, '')
        .replaceAll(_space, ' ')
        .trim();
    if (merged.isNotEmpty) {
      passages.add(
        PassageEntity(
          section: section,
          reference: '$volume:$page',
          text: merged,
          normalized: normalizeMaktabaText(merged),
        ),
      );
    }
    buffer.clear();
  }

  for (final raw in lines) {
    if (!started) {
      started = raw.startsWith('#META#Header#End#');
      continue;
    }
    final line = raw.trimRight();
    if (line.startsWith('#META#')) continue;

    final pageMatch = _pageReference.firstMatch(line);
    if (pageMatch != null) {
      final body = _cleanLine(line.replaceAll(_pageReference, ''));
      if (body.isNotEmpty) buffer.add(body);
      flush();
      volume = int.parse(pageMatch.group(1)!);
      page = int.parse(pageMatch.group(2)!);
      continue;
    }

    final headingMatch = _heading.firstMatch(line);
    if (headingMatch != null) {
      flush();
      final title = headingMatch.group(1)!.trim();
      if (title.replaceAll(_numberingOnly, '').isEmpty) {
        wantsTitle = true;
      } else {
        section = title;
        wantsTitle = false;
      }
      continue;
    }

    final content = _cleanLine(line);
    if (content.isEmpty) continue;
    if (wantsTitle) {
      section = content.length > 90 ? '${content.substring(0, 90)}…' : content;
      wantsTitle = false;
    }
    buffer.add(content);
  }
  flush();
  return _finishPassages(passages);
}
