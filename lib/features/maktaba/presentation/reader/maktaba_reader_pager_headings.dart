import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_page_items.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_pager.dart';

extension MaktabaReaderPagerHeadings on MaktabaReaderPager {
  void addHeading(String text, {required double gap}) {
    final style = pagination.typography.heading;
    final painter = pagination.painterFor(
      text,
      style,
      pagination.bodySize.width,
      TextAlign.center,
    );
    place(
      (gap) => MaktabaReaderHeadingItem(
        text: text,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }

  // Ornament that closes a chapter and opens the next one.
  void addChapterBreak({required double gap}) {
    const height = 1.0;
    place(
      (gap) => MaktabaReaderChapterBreakItem(
        leadingGap: gap,
        height: height,
      ),
      height,
      gap,
    );
  }

  void addNote(String text, {required double gap, double indent = 0}) {
    final style = pagination.typography.note;
    final painter = pagination.painterFor(
      text,
      style,
      pagination.bodySize.width - indent,
      TextAlign.start,
    );
    place(
      (gap) => MaktabaReaderNoteItem(
        text: text,
        indent: indent,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }

  void addReference(String reference, {required double gap}) {
    final text = '﴿$reference﴾';
    final style = pagination.typography.reference;
    final painter = pagination.painterFor(
      text,
      style,
      pagination.bodySize.width,
      TextAlign.start,
    );
    place(
      (gap) => MaktabaReaderReferenceItem(
        text: text,
        leadingGap: gap,
        height: painter.height,
      ),
      painter.height,
      gap,
    );
  }
}
