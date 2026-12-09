import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

// Binding shadow along the spine (right edge in RTL).
class MaktabaPaperSpineShadow extends StatelessWidget {
  const MaktabaPaperSpineShadow({required this.palette, super.key});

  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: 0,
    bottom: 0,
    start: 0,
    width: 16,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            palette.spineShadow,
            palette.spineShadow.withValues(alpha: 0),
          ],
        ),
      ),
    ),
  );
}
