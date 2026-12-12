/// One entry of a book's contents: an OpenITI chapter or a hadith section.
class MaktabaReaderChapter {
  const MaktabaReaderChapter({
    required this.title,
    this.name,
    this.number,
    this.count = 0,
  });

  /// Title shown in the contents tree and the running head.
  final String title;

  /// Chapter name of an OpenITI book, used to filter its passages.
  final String? name;

  /// Section number of a hadith collection.
  final int? number;

  /// Passages inside the chapter; 0 when the count is not known.
  final int count;

  /// Stable identity, used for selection and keys.
  String get key => number != null ? 'n$number' : (name ?? title);
}
