import 'package:sana/features/maktaba/domain/enums/book_kind.dart';

class BookEntity {
  const BookEntity({
    required this.id,
    required this.title,
    required this.author,
    required this.categoryKey,
    required this.kind,
    required this.reference,
    required this.source,
    required this.license,
    this.language = 'ar',
    this.sizeKb = 0,
    this.authorDeathYear = 0,
    this.isShia = false,
    this.normalized = '',
  });

  final String id;
  final String title;
  final String author;
  final String categoryKey;
  final BookKind kind;

  /// Hadith edition id, OpenITI repository path, or tafsir slug.
  final String reference;
  final String source;
  final String license;
  final String language;
  final int sizeKb;
  final int authorDeathYear;

  /// OpenITI's own Shia tag, used by the hide-Shia setting.
  final bool isShia;

  /// Normalized title + author, prepared for search.
  final String normalized;

  /// Key used to save and restore this book's reading position. Tafsir books
  /// share one position across their surahs, keyed by their slug.
  String get readingPositionKey =>
      kind == BookKind.tafsir ? 'tafsir:$reference' : id;
}
