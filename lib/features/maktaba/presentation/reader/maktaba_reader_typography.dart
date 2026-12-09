import 'package:flutter/material.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

/// Reader typography shared by pagination and rendering.
///
/// Pagination measures with these exact styles, so a page never overflows and
/// the text keeps the same rhythm when it is split across pages.
class MaktabaReaderTypography {
  const MaktabaReaderTypography({
    required this.body,
    required this.hadith,
    required this.ayah,
    required this.heading,
    required this.note,
    required this.reference,
  });

  final TextStyle body;
  final TextStyle hadith;
  final TextStyle ayah;
  final TextStyle heading;
  final TextStyle note;
  final TextStyle reference;

  // The stored setting is tuned for the old compact card; Amiri reads a little
  // smaller at the same pixel size, so the body gains two points.
  static const double _bodyOffset = 2;

  factory MaktabaReaderTypography.of(
    BuildContext context,
    double fontSize,
    MaktabaReaderPalette palette,
  ) => MaktabaReaderTypography(
    body: TextStyle(
      fontFamily: AppFontsFamily.amiriQuran,
      fontSize: fontSize + _bodyOffset,
      height: 1.95,
      color: palette.ink,
    ),
    hadith: TextStyle(
      fontFamily: AppFontsFamily.amiriQuran,
      fontSize: fontSize + 1.5,
      height: 1.95,
      color: palette.ink,
    ),
    ayah: TextStyle(
      fontFamily: AppFontsFamily.amiriQuran,
      fontSize: fontSize + 5,
      height: 1.75,
      color: palette.ink,
    ),
    heading: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.5,
      letterSpacing: 0.1,
      color: palette.accent,
    ),
    note: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 10.5,
      height: 1.4,
      color: palette.inkSoft,
    ),
    reference: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 10.5,
      height: 1.4,
      color: palette.inkSoft,
    ),
  );
}
