/// One selectable chapter or hadith section.
class MaktabaSectionEntry {
  const MaktabaSectionEntry({
    required this.title,
    this.name,
    this.number,
    this.isLatin = false,
  });

  final String title;

  /// OpenITI chapter name; null for the "whole book" entry.
  final String? name;

  /// Hadith section number.
  final int? number;

  /// True when the source title is English and should render left to right.
  final bool isLatin;
}
