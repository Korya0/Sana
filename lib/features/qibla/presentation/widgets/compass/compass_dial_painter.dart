import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';

class CompassDialPainter extends CustomPainter {
  CompassDialPainter({
    required this.heading,
    required this.qiblaDirection,
    required this.isFacing,
    required this.approachFactor,
    required this.activeColor,
    required this.neutralColor,
    required this.backgroundColor,
  });

  static const _half = 0.5;
  static const _fullTurn = 360.0;
  static const _halfTurn = 180.0;
  static const _degreesToRadians = math.pi / _halfTurn;
  static const _tickAngleStepDegrees = 5.0;
  static const _ringRadiusRatio = 0.92;
  static const _needleTipRatio = 0.62;
  static const _ringWidthFactor = 2.0;
  static const _needleWidthFacingFactor = 2.5;
  static const _needleWidthNormalFactor = 2.0;
  static const _hubStrokeFactor = 2.0;
  // First steps sit under the Kaaba badge
  static const _kaabaClearanceSteps = 2;
  static const _facingHighlightToStep = 5;
  static const _aheadWindowDegrees = 25.0;
  static const _behindMarginDegrees = 5.0;
  static const _tickFadeDegrees = 5.0;

  final double heading; // phone heading in degrees
  final double qiblaDirection; // Qibla bearing in degrees
  final bool isFacing;
  final double approachFactor; // 1.0 when approaching Qibla, 0.0 when turning away
  final Color activeColor;
  final Color neutralColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * _half, size.height * _half);
    final radius = size.width * _half;
    final needleRad = (qiblaDirection - heading) * _degreesToRadians;
    final needleOffsetDegrees =
        ((qiblaDirection - heading) % _fullTurn + _fullTurn + _halfTurn) %
            _fullTurn -
        _halfTurn;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Fixed ring
    final ringPaint = Paint()
      ..color = activeColor
      ..strokeWidth = AppSize.borderWidth * _ringWidthFactor
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset.zero, radius * _ringRadiusRatio, ringPaint);

    // Uniform ticks that light up along the needle's path when approaching Qibla
    _drawTickMarks(canvas, radius, needleOffsetDegrees);

    // Needle turns toward the Qibla
    canvas.save();
    canvas.rotate(needleRad);
    _drawNeedle(canvas, radius);
    canvas.restore();

    // Center hub
    _drawCenterHub(canvas);

    canvas.restore();
  }

  void _drawTickMarks(
    Canvas canvas,
    double radius,
    double needleOffsetDegrees,
  ) {
    final tickPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = AppSize.borderWidth
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < AppConstants.qiblaCompassTicks; i++) {
      // Signed step from the top: -35..36
      final step = i <= AppConstants.qiblaCompassTicks ~/ 2
          ? i
          : i - AppConstants.qiblaCompassTicks;
      final distance = step.abs();
      if (distance < _kaabaClearanceSteps) continue;

      final double lit;
      if (isFacing) {
        lit = distance <= _facingHighlightToStep
            ? AppConstants.progressComplete
            : AppConstants.progressStart;
      } else {
        final tickAngle = step * _tickAngleStepDegrees;
        // Signed distance ahead of the needle toward 0° (Kaaba)
        final aheadDelta = needleOffsetDegrees >= AppConstants.progressStart
            ? needleOffsetDegrees - tickAngle
            : tickAngle - needleOffsetDegrees;

        final inAheadWindow =
            (step * needleOffsetDegrees) >= AppConstants.progressStart &&
            aheadDelta >= -_behindMarginDegrees &&
            aheadDelta <= _aheadWindowDegrees + _tickFadeDegrees;

        final reachLit = inAheadWindow
            ? ((_aheadWindowDegrees + _tickFadeDegrees - aheadDelta) /
                      _tickFadeDegrees)
                  .clamp(
                    AppConstants.progressStart,
                    AppConstants.progressComplete,
                  )
            : AppConstants.progressStart;

        lit = reachLit * approachFactor;
      }

      final angle = i * _tickAngleStepDegrees * _degreesToRadians;
      tickPaint.color = Color.lerp(
        neutralColor.withValues(alpha: AppConstants.opacityDisabled),
        activeColor,
        lit,
      )!;

      final startR = radius * _ringRadiusRatio - AppSize.p8 - AppSize.p4;
      final endR = radius * _ringRadiusRatio - AppSize.p4;
      canvas.drawLine(
        Offset(startR * math.sin(angle), -startR * math.cos(angle)),
        Offset(endR * math.sin(angle), -endR * math.cos(angle)),
        tickPaint,
      );
    }
  }

  void _drawNeedle(Canvas canvas, double radius) {
    final paint = Paint()
      ..color = activeColor
      ..strokeWidth =
          AppSize.borderWidth *
          (isFacing ? _needleWidthFacingFactor : _needleWidthNormalFactor)
      ..style = PaintingStyle.stroke;

    final tipR = radius * _needleTipRatio;
    final headLength = AppSize.p16;
    final headHalfWidth = AppSize.p8;

    // Shaft
    canvas.drawLine(
      Offset(0, -AppSize.p12),
      Offset(0, -(tipR - headLength)),
      paint,
    );

    // Diamond head
    final head = Path()
      ..moveTo(0, -tipR)
      ..lineTo(headHalfWidth, -(tipR - headLength * _half))
      ..lineTo(0, -(tipR - headLength))
      ..lineTo(-headHalfWidth, -(tipR - headLength * _half))
      ..close();
    canvas.drawPath(
      head,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.fill,
    );
  }

  void _drawCenterHub(Canvas canvas) {
    final hubPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, AppSize.p12, hubPaint);

    final hubStroke = Paint()
      ..color = activeColor
      ..strokeWidth = AppSize.borderWidth * _hubStrokeFactor
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(Offset.zero, AppSize.p12, hubStroke);

    final dotPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, AppSize.p4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) {
    return heading != oldDelegate.heading ||
        qiblaDirection != oldDelegate.qiblaDirection ||
        isFacing != oldDelegate.isFacing ||
        approachFactor != oldDelegate.approachFactor ||
        activeColor != oldDelegate.activeColor ||
        neutralColor != oldDelegate.neutralColor ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}
