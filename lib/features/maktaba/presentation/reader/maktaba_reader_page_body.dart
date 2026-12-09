import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hadith_row.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_paginator.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_tafsir_marker.dart';

/// Renders the measured items of one page with the same spacing the paginator
/// used, so a page never overflows.
class MaktabaReaderPageBody extends StatelessWidget {
  const MaktabaReaderPageBody({
    required this.page,
    required this.typography,
    required this.palette,
    super.key,
  });

  final MaktabaReaderPage page;
  final MaktabaReaderTypography typography;
  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in page.items) ...[
        if (item.leadingGap > 0) SizedBox(height: item.leadingGap),
        _item(item),
      ],
    ],
  );

  Widget _item(MaktabaReaderPageItem item) => switch (item) {
    MaktabaReaderHeadingItem(:final text) => Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: typography.heading,
    ),
    MaktabaReaderTextItem(:final text) => Text(
      text,
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
      style: typography.body,
    ),
    MaktabaReaderHadithItem(:final text, :final number) => MaktabaHadithRow(
      text: text,
      number: number,
      typography: typography,
      palette: palette,
    ),
    MaktabaReaderAyahItem(:final text) => Text(
      text,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: typography.ayah,
    ),
    MaktabaReaderNoteItem(:final text, :final indent) => Padding(
      padding: EdgeInsetsDirectional.only(start: indent),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        style: typography.note,
      ),
    ),
    MaktabaReaderReferenceItem(:final text) => Text(
      text,
      textAlign: TextAlign.start,
      textDirection: TextDirection.rtl,
      style: typography.reference,
    ),
    MaktabaReaderTafsirMarkerItem() => MaktabaTafsirMarker(
      palette: palette,
      typography: typography,
    ),
  };
}
