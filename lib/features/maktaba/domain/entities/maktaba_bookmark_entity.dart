/// A page the user marked to come back to.
///
/// A bookmark is a descriptor only: the book, the chapter it belongs to, the
/// character offset of the page and the page number shown in the sheet. No book
/// text is stored and no reading time is kept.
class MaktabaBookmarkEntity {
  const MaktabaBookmarkEntity({
    required this.bookId,
    required this.bookTitle,
    required this.pageNumber,
    required this.offset,
    this.section,
    this.sectionNumber,
  });

  final String bookId;
  final String bookTitle;
  final int pageNumber;
  final double offset;
  final String? section;
  final int? sectionNumber;

  /// Stable identity of the marked page, used to detect and remove it again.
  String get key => '$bookId|${sectionNumber ?? ''}|$offset';
}
