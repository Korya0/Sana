import 'package:flutter/material.dart';
import 'package:sana/core/theme/extensions/maktaba_reader_colors.dart';

class MaktabaHairline extends StatelessWidget {
  const MaktabaHairline({required this.palette, super.key});

  final MaktabaReaderColors palette;

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.7, color: palette.hairline);
}
