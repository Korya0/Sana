import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_items.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pagination.dart';

class MaktabaReaderPager {
  MaktabaReaderPager(this.pagination);

  final MaktabaReaderPagination pagination;

  final List<MaktabaReaderPage> pages = [];
  MaktabaReaderPageDraft draft = MaktabaReaderPageDraft(0);
  int offset = 0;

  double get remaining => pagination.bodySize.height - draft.used;

  bool get isEmptyDraft => draft.items.isEmpty;

  MaktabaReaderDocument finish() {
    if (draft.items.isNotEmpty) finishPage();
    return MaktabaReaderDocument(List.unmodifiable(pages));
  }

  void finishPage() {
    if (draft.items.isEmpty) return;
    pages.add(
      MaktabaReaderPage(
        items: List.unmodifiable(draft.items),
        startOffset: draft.startOffset,
      ),
    );
    draft = MaktabaReaderPageDraft(offset);
  }

  void place(
    MaktabaReaderPageItem Function(double gap) build,
    double height,
    double gap,
  ) {
    if (isEmptyDraft) {
      gap = 0;
    } else if (gap + height > remaining + MaktabaReaderPagination.epsilon) {
      finishPage();
      gap = 0;
    }
    draft.items.add(build(gap));
    draft.used += gap + height;
  }

  MaktabaReaderPageItem buildItem({
    required String text,
    required MaktabaReaderTextKind kind,
    required double gap,
    required double height,
    required String? badge,
  }) {
    switch (kind) {
      case MaktabaReaderTextKind.hadith:
        return MaktabaReaderHadithItem(
          text: text,
          number: badge,
          leadingGap: gap,
          height: height,
        );
      case MaktabaReaderTextKind.ayah:
        return MaktabaReaderAyahItem(
          text: text,
          leadingGap: gap,
          height: height,
        );
      case MaktabaReaderTextKind.body:
        return MaktabaReaderTextItem(
          text: text,
          leadingGap: gap,
          height: height,
        );
    }
  }
}

class MaktabaReaderPageDraft {
  MaktabaReaderPageDraft(this.startOffset);

  final int startOffset;
  final List<MaktabaReaderPageItem> items = [];
  double used = 0;
}
