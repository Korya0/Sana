import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';

/// Reader typography shared by pagination and rendering.
///
/// Pagination measures with these exact styles, so a page never overflows and
/// the text keeps the same rhythm when it is split across pages.
///
/// Every style names its decoration explicitly: the app-level fallback text
/// style underlines text in yellow, and a style that leaves the decoration out
/// inherits it.
class MaktabaReaderTypography {
  const MaktabaReaderTypography({
    required this.body,
    required this.hadith,
    required this.heading,
    required this.note,
    required this.reference,
  });

  final TextStyle body;
  final TextStyle hadith;
  final TextStyle heading;
  final TextStyle note;
  final TextStyle reference;

  // Amiri reads a little smaller than Cairo at the same pixel size, so the
  // stored size gains two points for the body.
  static const double _bodyOffset = 2;

  factory MaktabaReaderTypography.of(
    double fontSize,
    MaktabaReaderColors palette,
  ) => MaktabaReaderTypography(
    body: TextStyle(
      fontFamily: AppFontsFamily.amiriQuran,
      fontSize: fontSize + _bodyOffset,
      height: 1.95,
      color: palette.ink,
      decoration: TextDecoration.none,
      decorationColor: palette.ink,
    ),
    hadith: TextStyle(
      fontFamily: AppFontsFamily.amiriQuran,
      fontSize: fontSize + 1.5,
      height: 1.95,
      color: palette.ink,
      decoration: TextDecoration.none,
      decorationColor: palette.ink,
    ),
    heading: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.5,
      letterSpacing: 0.1,
      color: palette.accent,
      decoration: TextDecoration.none,
      decorationColor: palette.accent,
    ),
    note: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 10.5,
      height: 1.4,
      color: palette.inkSoft,
      decoration: TextDecoration.none,
      decorationColor: palette.inkSoft,
    ),
    reference: TextStyle(
      fontFamily: AppFontsFamily.cairo,
      fontSize: 10.5,
      height: 1.4,
      color: palette.inkSoft,
      decoration: TextDecoration.none,
      decorationColor: palette.inkSoft,
    ),
  );
}
