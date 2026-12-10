import 'dart:convert';

import 'package:sana/features/maktaba/domain/entities/book_entity.dart';
import 'package:sana/features/maktaba/domain/enums/book_kind.dart';
import 'package:sana/features/maktaba/domain/utils/maktaba_text_normalizer.dart';

final _latinLetters = RegExp(r'[A-Za-z]');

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
    // Nothing in Latin letters may surface in the library, titles included.
    if (_latinLetters.hasMatch(title) || _latinLetters.hasMatch(author)) {
      continue;
    }
    books.add(
      BookEntity(
        id: uri,
        title: title,
        author: author,
        categoryKey: '${values[5] ?? ''}',
        kind: BookKind.openiti,
        reference: maktabaOpenitiPath(uri),
        source: 'نص عربي مفتوح المصدر',
        license: 'رخصة مفتوحة المصدر (غير تجارية)',
        sizeKb: (values[4] as num?)?.toInt() ?? 0,
        authorDeathYear: (values[3] as num?)?.toInt() ?? 0,
        isShia: (values[6] as num?)?.toInt() == 1,
        normalized: normalizeMaktabaText('$title $author'),
      ),
    );
  }
  return books;
}
