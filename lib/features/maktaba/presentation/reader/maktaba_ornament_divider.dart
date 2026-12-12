import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_hairline.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_paper_metrics.dart';

class MaktabaOrnamentDivider extends StatelessWidget {
  const MaktabaOrnamentDivider({required this.palette, super.key});

  final MaktabaReaderColors palette;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MaktabaPaperMetrics.dividerHeight,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
