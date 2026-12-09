import 'package:flutter/material.dart';
import 'package:sana/features/maktaba/presentation/reader/maktaba_reader_palette.dart';

class MaktabaPageCornerPainter extends CustomPainter {
  const MaktabaPageCornerPainter(this.palette);

  final MaktabaReaderPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final fold = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fold, Paint()..color = palette.fold);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width, size.height),
      Paint()
        ..color = palette.foldLine
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant MaktabaPageCornerPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
