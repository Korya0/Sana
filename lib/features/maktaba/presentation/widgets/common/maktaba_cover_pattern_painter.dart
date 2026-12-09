import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';

// Large octagonal medallions in gold ink over the leather, then a vignette that
// darkens the bottom so the title block reads clearly; decorative only.
class MaktabaCoverPatternPainter extends CustomPainter {
  const MaktabaCoverPatternPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth
      ..color = maktabaCoverGold.withValues(alpha: 0.14);
    final innerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSize.borderWidth
      ..color = maktabaCoverGold.withValues(alpha: 0.08);

    final step = size.width * 0.48;
    final radius = step * 0.66;
    for (var row = 0; row * step < size.height + step; row++) {
      for (var col = 0; col * step < size.width + step; col++) {
        final center = Offset(
          (col * step) + (row.isEven ? step * 0.5 : 0),
          row * step,
        );
        canvas.drawPath(_octagon(center, radius), outerPaint);
        canvas.drawPath(_octagon(center, radius * 0.6), innerPaint);
      }
    }

    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment.topCenter,
          radius: 1.15,
          colors: [
            AppColorsCommon.transparent,
            AppColorsCommon.black.withValues(alpha: 0.22),
          ],
          stops: const [0.55, 1],
        ).createShader(rect),
    );
  }

  Path _octagon(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = (math.pi / 4 * i) + (math.pi / 8);
      final point = Offset(
        center.dx + (radius * math.cos(angle)),
        center.dy + (radius * math.sin(angle)),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant MaktabaCoverPatternPainter oldDelegate) => false;
}
