class PassageEntity {
  const PassageEntity({
    required this.section,
    required this.reference,
    required this.text,
    this.note,
    this.normalized = '',
  });

  final String section;
  final String reference;
  final String text;

  /// Optional source note, such as a hadith grade.
  final String? note;
  final String normalized;
}
