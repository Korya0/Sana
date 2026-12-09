import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hairline.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaOrnamentDivider extends StatelessWidget {
  const MaktabaOrnamentDivider({required this.palette, super.key});

  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MaktabaPaperMetrics.dividerHeight,
    child: Row(
      children: [
        Expanded(child: MaktabaHairline(palette: palette)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                border: Border.all(
                  color: palette.accent.withValues(alpha: 0.55),
                  width: 0.8,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: MaktabaHairline(palette: palette)),
      ],
    ),
  );
}
