import 'package:flutter/material.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/core/utils/context_extension.dart';

/// Warm desk-and-paper colors for the PDF-like reader.
///
/// The palette follows the app brightness so dark mode keeps the same paper
/// metaphor instead of falling back to a flat black screen.
class MaktabaReaderPalette {
  const MaktabaReaderPalette({
    required this.deskTop,
    required this.deskBottom,
    required this.paper,
    required this.paperEdge,
    required this.paperBack,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.hairline,
    required this.paperShadow,
    required this.spineShadow,
    required this.fold,
    required this.foldLine,
  });

  final Color deskTop;
  final Color deskBottom;
  final Color paper;
  final Color paperEdge;
  final Color paperBack;
  final Color ink;
  final Color inkSoft;
  final Color accent;
  final Color hairline;
  final Color paperShadow;
  final Color spineShadow;
  final Color fold;
  final Color foldLine;

  static const MaktabaReaderPalette _light = MaktabaReaderPalette(
    deskTop: Color(0xFFEFE8DA),
    deskBottom: Color(0xFFE3DAC9),
    paper: Color(0xFFFCF8ED),
    paperEdge: Color(0xFFE7DCC6),
    paperBack: Color(0xFFF3EBD9),
    ink: Color(0xFF2B2419),
    inkSoft: Color(0xFF7C7060),
    accent: Color(0xFF40604A),
    hairline: Color(0xFFDED2B9),
    paperShadow: Color(0x2A4A3C29),
    spineShadow: Color(0x146F5F45),
    fold: Color(0xFFEFE5D0),
    foldLine: Color(0x55A79778),
  );

  static const MaktabaReaderPalette _dark = MaktabaReaderPalette(
    deskTop: Color(0xFF14120E),
    deskBottom: Color(0xFF1D1913),
    paper: Color(0xFF221E17),
    paperEdge: Color(0xFF373024),
    paperBack: Color(0xFF1A1712),
    ink: Color(0xFFF1E8D7),
    inkSoft: Color(0xFFA79A85),
    accent: Color(0xFFD4AF37),
    hairline: Color(0xFF3B3325),
    paperShadow: Color(0x66000000),
    spineShadow: Color(0x1FFFFFFF),
    fold: Color(0xFF2C271F),
    foldLine: Color(0x55938260),
  );

  static MaktabaReaderPalette of(BuildContext context) =>
      context.isDark ? _dark : _light;
}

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
