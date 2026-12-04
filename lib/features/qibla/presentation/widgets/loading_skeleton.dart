import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';
import 'package:sana/features/qibla/presentation/widgets/message_card.dart';

// Shimmer timing
const int _shimmerMs = 1400;
const double _sweepEnd = 0.8;
const double _bandWidthFactor = 0.5;
const double _bandPeakAlpha = 0.75;

// Dial geometry, same ratios as the real dial
const double _ringRatio = 0.92;
const double _innerDiscRatio = 0.58;
const double _kaabaRatio = 0.92;
const double _innerDiscAlpha = 0.55;
const double _kaabaAlpha = 0.7;
const double _half = 0.5;
const double _lineWidthPrimary = 0.62;
const double _lineWidthSecondary = 0.4;

class QiblaLoadingSkeleton extends StatefulWidget {
  const QiblaLoadingSkeleton({super.key});

  @override
  State<QiblaLoadingSkeleton> createState() => _QiblaLoadingSkeletonState();
}

class _QiblaLoadingSkeletonState extends State<QiblaLoadingSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _shimmerMs),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Static skeleton under reduce motion
    if (context.reduceMotion) {
      _controller
        ..stop()
        ..value = AppConstants.progressStart;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Builds skeleton
  @override
  Widget build(BuildContext context) {
    final content = IgnorePointer(
      child: Column(
        children: [
          // Message card
          Padding(
            padding: AppSize.shp,
            child: const _CardSkeleton(),
          ),
          AppGap.h(AppSize.p24),

          // Compass
          const Expanded(child: Center(child: _CompassSkeleton())),
          AppGap.h(AppSize.sbp),
        ],
      ),
    );

    if (context.reduceMotion) return content;

    // One band over the whole screen
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _controller,
      child: content,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => _bandShader(bounds, isRtl),
        child: child,
      ),
    );
  }

  // Band position, with a short rest after each sweep
  Shader _bandShader(Rect bounds, bool isRtl) {
    final sweep = Curves.easeInOut.transform(
      (_controller.value / _sweepEnd).clamp(
        AppConstants.progressStart,
        AppConstants.progressComplete,
      ),
    );
    final band = bounds.width * _bandWidthFactor;
    final travel = -band + sweep * (bounds.width + band);
    final dx = isRtl ? bounds.width - band - travel : travel;

    return LinearGradient(
      colors: [
        AppColorsCommon.white.withValues(alpha: AppConstants.progressStart),
        AppColorsCommon.white.withValues(alpha: _bandPeakAlpha),
        AppColorsCommon.white.withValues(alpha: AppConstants.progressStart),
      ],
    ).createShader(Rect.fromLTWH(dx, bounds.top, band, bounds.height));
  }
}

// Same size as the real message card, painted as blocks
class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    final base = context.color.dividerColor;

    return Stack(
      children: [
        // Hidden real card keeps the exact height
        const Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: QiblaMessageCard(
            title: AppStrings.qiblaFacing,
            subtitle: AppStrings.qiblaHoldInDirection,
            tone: QiblaGuidanceTone.normal,
            remainingDegrees: 0,
          ),
        ),
        Positioned.fill(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: context.color.secondaryScaffoldBackgroundColor,
              border: Border.all(
                color: base,
                width: AppSize.borderWidth,
              ),
              borderRadius: BorderRadius.circular(AppSize.r16),
            ),
            child: Row(
              children: [
                // Side bar
                Container(width: AppSize.w4, color: base),

                // Icon and text lines
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(AppSize.p20),
                    child: Row(
                      children: [
                        _Block(
                          width: AppSize.w40,
                          height: AppSize.h40,
                          color: base,
                          isCircle: true,
                        ),
                        AppGap.w(AppSize.p16),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Line(widthFactor: _lineWidthPrimary, color: base),
                              AppGap.h(AppSize.p8),
                              _Line(
                                widthFactor: _lineWidthSecondary,
                                color: base,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: widthFactor,
    alignment: AlignmentDirectional.centerStart,
    child: _Block(height: AppSize.p12, color: color),
  );
}

class _Block extends StatelessWidget {
  const _Block({
    required this.height,
    required this.color,
    this.width,
    this.isCircle = false,
  });

  final double height;
  final double? width;
  final Color color;
  final bool isCircle;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: isCircle ? null : BorderRadius.circular(height * _half),
    ),
  );
}

// Solid disc, inner disc, badge and centre dot
class _CompassSkeleton extends StatelessWidget {
  const _CompassSkeleton();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppSize.compassDiameter,
    height: AppSize.compassDiameter,
    child: CustomPaint(
      painter: _CompassSkeletonPainter(
        color: context.color.dividerColor,
        background: context.color.scaffoldBackgroundColor,
        badgeSize: AppSize.qiblaKaabaIconSize,
        dotSize: AppSize.qiblaCenterDotSize,
      ),
    ),
  );
}

class _CompassSkeletonPainter extends CustomPainter {
  const _CompassSkeletonPainter({
    required this.color,
    required this.background,
    required this.badgeSize,
    required this.dotSize,
  });

  final Color color;
  final Color background;
  final double badgeSize;
  final double dotSize;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width * _half;
    final center = Offset(radius, radius);
    final disc = radius * _ringRatio;

    // Outer disc
    canvas.drawCircle(center, disc, Paint()..color = color);

    // Inner disc
    canvas.drawCircle(
      center,
      disc * _innerDiscRatio,
      Paint()..color = background.withValues(alpha: _innerDiscAlpha),
    );

    // Kaaba badge spot
    canvas.drawCircle(
      center.translate(AppConstants.progressStart, -radius * _kaabaRatio),
      badgeSize * _half,
      Paint()..color = background.withValues(alpha: _kaabaAlpha),
    );

    // Centre dot
    canvas.drawCircle(center, dotSize, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CompassSkeletonPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.background != background;
}

// Cross-fade between state views, wrap the body with a key per state type
class QiblaStateSwitcher extends StatelessWidget {
  const QiblaStateSwitcher({required this.child, super.key});

  final Widget child;

  // Builds switcher
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: context.reduceMotion
        ? Duration.zero
        : AppConstants.animationFast200ms,
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.passthrough,
      children: [...previous, ?current],
    ),
    child: child,
  );
}
