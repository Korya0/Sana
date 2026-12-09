import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

/// Warm gradient surface behind the paper.
class MaktabaReaderDesk extends StatelessWidget {
  const MaktabaReaderDesk({
    required this.palette,
    required this.child,
    super.key,
  });

  final MaktabaReaderPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.deskTop, palette.deskBottom],
      ),
    ),
    child: child,
  );
}
