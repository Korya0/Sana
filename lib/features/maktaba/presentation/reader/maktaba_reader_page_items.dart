// A piece of a printed page. Every item knows the empty space that precedes it
// so the page body can reproduce the exact rhythm used while measuring.
sealed class MaktabaReaderPageItem {
  const MaktabaReaderPageItem({
    required this.leadingGap,
    required this.height,
  });

  final double leadingGap;
  final double height;
}

class MaktabaReaderHeadingItem extends MaktabaReaderPageItem {
  const MaktabaReaderHeadingItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderTextItem extends MaktabaReaderPageItem {
  const MaktabaReaderTextItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderHadithItem extends MaktabaReaderPageItem {
  const MaktabaReaderHadithItem({
    required this.text,
    required super.leadingGap,
    required super.height,
    this.number,
  });

  final String text;

  /// Circled hadith number, shown only on the first fragment.
  final String? number;
}

class MaktabaReaderAyahItem extends MaktabaReaderPageItem {
  const MaktabaReaderAyahItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderNoteItem extends MaktabaReaderPageItem {
  const MaktabaReaderNoteItem({
    required this.text,
    required super.leadingGap,
    required super.height,
    this.indent = 0,
  });

  final String text;
  final double indent;
}

class MaktabaReaderReferenceItem extends MaktabaReaderPageItem {
  const MaktabaReaderReferenceItem({
    required this.text,
    required super.leadingGap,
    required super.height,
  });

  final String text;
}

class MaktabaReaderTafsirMarkerItem extends MaktabaReaderPageItem {
  const MaktabaReaderTafsirMarkerItem({
    required super.leadingGap,
    required super.height,
  });
}
