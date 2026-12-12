import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';

/// Keeps the last pagination only: a page size or font change rebuilds it, and
/// an old document is never needed again.
class MaktabaReaderDocumentCache {
  Object? _key;
  MaktabaReaderDocument? _document;

  // The document built last, or null before the first build.
  MaktabaReaderDocument? peek() => _document;

  MaktabaReaderDocument documentFor(
    Object key,
    MaktabaReaderDocument Function() build,
  ) {
    if (_key == key && _document != null) return _document!;
    final document = build();
    _key = key;
    _document = document;
    return document;
  }
}
