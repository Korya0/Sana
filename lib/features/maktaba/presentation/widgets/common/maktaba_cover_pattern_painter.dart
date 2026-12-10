import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/features/maktaba/presentation/widgets/common/maktaba_cover_gold.dart';

// Large octagonal medallions in gold ink over the leather, then a vignette that
// darkens the bottom so the title block reads clearly; decorative only.
class MaktabaCoverPatternPainter extends CustomPainter {
  const MaktabaCoverPatternPainter();

  // One painter serves every cover, and covers in a grid share one size, so
  // the vignette shader and the medallion paths are created once per size
  // instead of on every paint.
  static Size? _shaderSize;
  static Shader? _shader;
  static Size? _pathsSize;
  static List<Path> _outerPaths = const [];
  static List<Path> _innerPaths = const [];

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

    final (outers, inners) = _medallionPaths(size);
    for (var i = 0; i < outers.length; i++) {
      canvas.drawPath(outers[i], outerPaint);
      canvas.drawPath(inners[i], innerPaint);
    }

    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = _vignetteShader(rect, size));
  }

  Shader _vignetteShader(Rect rect, Size size) {
    final cached = _shader;
    if (cached != null && _shaderSize == size) return cached;
    final shader = RadialGradient(
      center: Alignment.topCenter,
      radius: 1.15,
      colors: [
        AppColorsCommon.transparent,
        AppColorsCommon.black.withValues(alpha: 0.22),
      ],
      stops: const [0.55, 1],
    ).createShader(rect);
    _shader = shader;
    _shaderSize = size;
    return shader;
  }

  (List<Path>, List<Path>) _medallionPaths(Size size) {
    if (_pathsSize == size) return (_outerPaths, _innerPaths);
    final step = size.width * 0.48;
    final radius = step * 0.66;
    final outers = <Path>[];
    final inners = <Path>[];
    for (var row = 0; row * step < size.height + step; row++) {
      for (var col = 0; col * step < size.width + step; col++) {
        final center = Offset(
          (col * step) + (row.isEven ? step * 0.5 : 0),
          row * step,
        );
        outers.add(_octagon(center, radius));
        inners.add(_octagon(center, radius * 0.6));
      }
    }
    _outerPaths = outers;
    _innerPaths = inners;
    _pathsSize = size;
    return (outers, inners);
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
