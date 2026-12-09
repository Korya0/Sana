import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_items.dart';

class MaktabaReaderPage {
  const MaktabaReaderPage({required this.items, required this.startOffset});

  final List<MaktabaReaderPageItem> items;

  /// Character offset of the first passage text on this page, used to resume
  /// reading even after the page size or font size changes.
  final int startOffset;
}

enum MaktabaReaderTextKind { body, hadith, ayah }

class MaktabaReaderDocument {
  const MaktabaReaderDocument(this.pages);

  final List<MaktabaReaderPage> pages;

  bool get isEmpty => pages.isEmpty;

  int get length => pages.length;

  // Page that contains the saved character offset, clamped to the document.
  int pageIndexForOffset(double offset) {
    if (pages.isEmpty) return 0;
    final target = offset.isFinite ? offset.round() : 0;
    var index = 0;
    for (var i = 0; i < pages.length; i++) {
      if (pages[i].startOffset <= target) {
        index = i;
      } else {
        break;
      }
    }
    return index;
  }
}
