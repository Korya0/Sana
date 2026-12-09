import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_fonts_family.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hairline.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaTafsirMarker extends StatelessWidget {
  const MaktabaTafsirMarker({
    required this.palette,
    required this.typography,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final MaktabaReaderTypography typography;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Transform.rotate(
        angle: math.pi / 4,
        child: Container(
          width: 4,
          height: 4,
          color: palette.accent.withValues(alpha: 0.7),
        ),
      ),
      const SizedBox(width: 7),
      Text(
        AppStrings.maktabaTafsirLabel,
        style: TextStyle(
          fontFamily: AppFontsFamily.cairo,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          height: 1.2,
          color: palette.accent,
        ),
      ),
      const SizedBox(width: 10),
      Expanded(child: MaktabaHairline(palette: palette)),
    ],
  );
}
