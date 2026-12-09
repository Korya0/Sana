import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaHairline extends StatelessWidget {
  const MaktabaHairline({required this.palette, super.key});

  final MaktabaReaderPalette palette;

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.7, color: palette.hairline);
}
