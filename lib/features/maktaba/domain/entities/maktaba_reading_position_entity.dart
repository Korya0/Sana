/// Where the user stopped reading a book, used to resume on the next visit.
///
/// The position is stored as a descriptor only: the chapter it belongs to and
/// a character offset inside the rendered text, so it survives a change of font
/// size or page size.
class MaktabaReadingPositionEntity {
  const MaktabaReadingPositionEntity({
    this.section,
    this.sectionNumber,
    this.offset = 0,
    this.progress = 0,
  });

  /// Chapter name of an OpenITI book, or null for the whole book.
  final String? section;

  /// Section number of a hadith collection.
  final int? sectionNumber;

  /// Character offset of the first visible page.
  final double offset;

  /// Share of the book already read, from 0 to 1.
  final double progress;
}
