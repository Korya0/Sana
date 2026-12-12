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
    this.authorDeathYear = 0,
    this.isShia = false,
    this.normalized = '',
  });

  final String id;
  final String title;
  final String author;
  final String categoryKey;
  final BookKind kind;

  /// Hadith edition id or the OpenITI repository path of the text.
  final String reference;
  final String source;
  final String license;
  final int authorDeathYear;

  /// OpenITI's own Shia tag, used by the internal hide-Shia filter.
  final bool isShia;

  /// Normalized title and author, prepared for search.
  final String normalized;

  /// Key of this book's saved reading position.
  String get readingPositionKey => id;
}
