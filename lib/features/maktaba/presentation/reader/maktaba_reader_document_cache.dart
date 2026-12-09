import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';

/// Caches the last paginated document for one reader view state.
class MaktabaReaderDocumentCache {
  Object? _key;
  MaktabaReaderDocument? _document;

  // Returns the cached document for [key], or builds and stores a new one.
  MaktabaReaderDocument documentFor(
    Object key,
    MaktabaReaderDocument Function() build,
  ) {
    final cached = _document;
    if (_key == key && cached != null) return cached;
    final document = build();
    _key = key;
    _document = document;
    return document;
  }
}
