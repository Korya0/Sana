// Where the user stopped reading a book, used to resume on the next visit.
class MaktabaReadingPositionEntity {
  const MaktabaReadingPositionEntity({
    this.section,
    this.sectionNumber,
    this.surah,
    this.offset = 0,
  });

  // Chapter name of an OpenITI book, or null for the whole book
  final String? section;

  // Section number of a hadith collection
  final int? sectionNumber;

  // Surah number of a tafsir
  final int? surah;

  // Scroll offset inside the restored section
  final double offset;
}
