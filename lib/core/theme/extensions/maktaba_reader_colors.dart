import 'package:flutter/material.dart';

/// Desk-and-paper colors of the Maktaba reader.
///
/// The reader keeps the same printed-paper metaphor in both themes instead of
/// falling back to a flat surface, so the palette follows the brightness the
/// theme was built for and widgets never branch on it.
class MaktabaReaderColors extends ThemeExtension<MaktabaReaderColors> {
  const MaktabaReaderColors({
    required this.deskTop,
    required this.deskBottom,
    required this.paper,
    required this.paperEdge,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.hairline,
    required this.paperShadow,
  });

  // Top of the desk gradient behind the paper
  final Color deskTop;
  // Bottom of the desk gradient
  final Color deskBottom;
  // Sheet fill
  final Color paper;
  // Sheet border
  final Color paperEdge;
  // Body text
  final Color ink;
  // Running head, page number and notes
  final Color inkSoft;
  // Chapter headings, ornaments and the active state
  final Color accent;
  // Hairlines inside a sheet
  final Color hairline;
  // Sheet drop shadow
  final Color paperShadow;

  static const MaktabaReaderColors light = MaktabaReaderColors(
    deskTop: Color(0xFFEFE8DA),
    deskBottom: Color(0xFFE3DAC9),
    paper: Color(0xFFFCF8ED),
    paperEdge: Color(0xFFE7DCC6),
    ink: Color(0xFF2B2419),
    inkSoft: Color(0xFF7C7060),
    accent: Color(0xFF40604A),
    hairline: Color(0xFFDED2B9),
    paperShadow: Color(0x2A4A3C29),
  );

  static const MaktabaReaderColors dark = MaktabaReaderColors(
    deskTop: Color(0xFF14120E),
    deskBottom: Color(0xFF1D1913),
    paper: Color(0xFF221E17),
    paperEdge: Color(0xFF373024),
    ink: Color(0xFFF1E8D7),
    inkSoft: Color(0xFFA79A85),
    accent: Color(0xFFD4AF37),
    hairline: Color(0xFF3B3325),
    paperShadow: Color(0x66000000),
  );

  @override
  MaktabaReaderColors copyWith({
    Color? deskTop,
    Color? deskBottom,
    Color? paper,
    Color? paperEdge,
    Color? ink,
    Color? inkSoft,
    Color? accent,
    Color? hairline,
    Color? paperShadow,
  }) => MaktabaReaderColors(
    deskTop: deskTop ?? this.deskTop,
    deskBottom: deskBottom ?? this.deskBottom,
    paper: paper ?? this.paper,
    paperEdge: paperEdge ?? this.paperEdge,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    accent: accent ?? this.accent,
    hairline: hairline ?? this.hairline,
    paperShadow: paperShadow ?? this.paperShadow,
  );

  @override
  MaktabaReaderColors lerp(
    ThemeExtension<MaktabaReaderColors>? other,
    double t,
  ) {
    if (other is! MaktabaReaderColors) return this;
    return MaktabaReaderColors(
      deskTop: Color.lerp(deskTop, other.deskTop, t)!,
      deskBottom: Color.lerp(deskBottom, other.deskBottom, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      paperEdge: Color.lerp(paperEdge, other.paperEdge, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      paperShadow: Color.lerp(paperShadow, other.paperShadow, t)!,
    );
  }
}
