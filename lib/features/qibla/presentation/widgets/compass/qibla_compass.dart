import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/utils/angle_utils.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_dial_painter.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/compass_kaaba_icon.dart';

class QiblaCompassDial extends StatefulWidget {
  const QiblaCompassDial({
    required this.direction,
    required this.phoneHeading,
    required this.isFacing,
    super.key,
  });

  final double direction;
  final double? phoneHeading;
  final bool isFacing;

  @override
  State<QiblaCompassDial> createState() => _QiblaCompassDialState();
}

class _QiblaCompassDialState extends State<QiblaCompassDial> {
  static const _half = 0.5;
  static const _halfTurn = 180.0;
  static const _ringRadiusRatio = 0.92;
  static const _directionDeadbandDegrees = 0.8;

  double _animatedHeading = AppConstants.progressStart;
  double _previousAbsOffset = _halfTurn;
  bool _isApproaching = true;

  @override
  void initState() {
    super.initState();
    _animatedHeading = widget.phoneHeading ?? AppConstants.progressStart;
    _previousAbsOffset = _computeAbsOffset(
      widget.direction,
      _animatedHeading,
    );
  }

  @override
  void didUpdateWidget(QiblaCompassDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.phoneHeading ?? AppConstants.progressStart;
    // Shortest turn
    final delta = AngleUtils.shortestTurn(target - _animatedHeading);
    _animatedHeading += delta;

    final absOffset = _computeAbsOffset(widget.direction, target);
    if (widget.isFacing) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset < _previousAbsOffset - _directionDeadbandDegrees) {
      _isApproaching = true;
      _previousAbsOffset = absOffset;
    } else if (absOffset > _previousAbsOffset + _directionDeadbandDegrees) {
      _isApproaching = false;
      _previousAbsOffset = absOffset;
    }
  }

  double _computeAbsOffset(double qiblaDirection, double heading) =>
      AngleUtils.shortestTurn(qiblaDirection - heading).abs();

  @override
  Widget build(BuildContext context) {
    final diameter = AppSize.w260;
    final radius = AppSize.w260 / 2;

    final targetHeading = _animatedHeading;
    final qiblaDirection = widget.direction;
    final isFacing = widget.isFacing;
    final targetApproach = (isFacing || _isApproaching)
        ? AppConstants.progressComplete
        : AppConstants.progressStart;

    final activeColor = context.color.iconBrand;
    final neutralColor = context.color.iconNeutral;
    final backgroundColor = context.color.scaffoldBackgroundColor;
    final duration = context.shouldReduceMotion
        ? Duration.zero
        : AppDurations.ms150;

    return Center(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetApproach),
          duration: duration,
          curve: AppCurves.easeOutCubic,
          builder: (context, approachFactor, _) =>
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: targetHeading),
                duration: duration,
                curve: AppCurves.easeOutCubic,
                builder: (context, animatedVal, _) {
                  // Normalized heading
                  final normalizedHeading = AngleUtils.normalize(animatedVal);

                  return Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Dial: one meaningful label for screen readers; the
                      // painted ticks and needle are decorative.
                      Semantics(
                        label: AppStrings.qiblaCompassSemantics,
                        container: true,
                        child: ExcludeSemantics(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              size: Size(diameter, diameter),
                              painter: CompassDialPainter(
                                heading: normalizedHeading,
                                qiblaDirection: qiblaDirection,
                                isFacing: isFacing,
                                approachFactor: approachFactor,
                                activeColor: activeColor,
                                neutralColor: neutralColor,
                                backgroundColor: backgroundColor,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Fixed Kaaba badge on top of the ring (decorative: the
                      // dial label and the message card carry the meaning).
                      PositionedDirectional(
                        start: radius - AppSize.icon34 * _half,
                        top:
                            radius * (1 - _ringRadiusRatio) -
                            AppSize.icon34 * _half,
                        child: const ExcludeSemantics(
                          child: CompassKaabaIcon(),
                        ),
                      ),
                    ],
                  );
                },
              ),
        ),
      ),
    );
  }
}
