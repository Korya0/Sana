import 'dart:convert';

import 'package:sana/features/maktaba/data/parsers/maktaba_parser_markers.dart';
import 'package:sana/features/maktaba/domain/entities/book_section_entity.dart';
import 'package:sana/features/maktaba/domain/entities/parsed_book_entity.dart';
import 'package:sana/features/maktaba/domain/entities/passage_entity.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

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
    final merged = stripMaktabaMarkers(buffer.join(' '));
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

    final pageMatch = maktabaPageReference.firstMatch(line);
    if (pageMatch != null) {
      final body = cleanMaktabaLine(
        line.replaceAll(maktabaPageReference, ''),
      );
      if (body.isNotEmpty) buffer.add(body);
      flush();
      volume = int.parse(pageMatch.group(1)!);
      page = int.parse(pageMatch.group(2)!);
      continue;
    }

    final headingMatch = maktabaHeading.firstMatch(line);
    if (headingMatch != null) {
      flush();
      final title = stripMaktabaMarkers(headingMatch.group(1)!);
      if (title.isEmpty || title.replaceAll(maktabaNumberingOnly, '').isEmpty) {
        wantsTitle = true;
      } else {
        section = title;
        wantsTitle = false;
      }
      continue;
    }

    final content = cleanMaktabaLine(line);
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
