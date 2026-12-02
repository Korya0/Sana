class TafsirAyahEntity {
  const TafsirAyahEntity({
    required this.number,
    required this.text,
    required this.tafsir,
  });

  final int number;
  final String text;

  /// Empty when the selected source has no tafsir for this ayah.
  final String tafsir;
}
