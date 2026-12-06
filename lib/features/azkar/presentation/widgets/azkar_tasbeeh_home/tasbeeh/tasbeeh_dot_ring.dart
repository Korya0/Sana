import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/features/azkar/presentation/widgets/common/rolling_number_text.dart';
import 'package:sana/core/constants/app_durations.dart';

/// How many of the 33 dots are filled for [count] and optional [target].
int tasbeehFilledDots({required int count, int? target}) {
  if (count <= 0) return 0;
  final span = (target != null && target > 0)
      ? target
      : AppConstants.tasbeehFreeModeCeiling;
  final filled = (AppConstants.tasbeehDotCount * count / span).round();
  return filled.clamp(0, AppConstants.tasbeehDotCount);
}

/// Free mode resets back to zero at [AppConstants.tasbeehFreeModeReset].
int tasbeehFreeModeCount(int count) =>
    count >= AppConstants.tasbeehFreeModeReset ? 0 : count;

/// 33-dot tasbeeh ring with entry count-up, dot pop, and round-complete pulse.
class TasbeehDotRing extends StatefulWidget {
  const TasbeehDotRing({
    required this.count,
    super.key,
    this.target,
    this.shouldStartCountUp = true,
  });

  final int count;
  final int? target;
  final bool shouldStartCountUp;

  @override
  State<TasbeehDotRing> createState() => _TasbeehDotRingState();
}

class _TasbeehDotRingState extends State<TasbeehDotRing>
    with TickerProviderStateMixin {
  late final AnimationController _countUp = AnimationController(
    vsync: this,
    duration: AppDurations.ms600,
  );
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: AppDurations.ms220,
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: AppDurations.ms420,
  );

  bool _countUpDone = false;
  bool _started = false;

  bool get _isComplete =>
      widget.target != null && widget.count >= widget.target!;

  @override
  void initState() {
    super.initState();
    _countUp.addStatusListener(_onCountUpStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.shouldReduceMotion) {
      _countUpDone = true;
      _countUp.value = AppConstants.progressComplete;
    }
    _maybeStartCountUp();
  }

  @override
  void didUpdateWidget(TasbeehDotRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shouldStartCountUp && !_countUpDone && !_countUp.isAnimating) {
      _maybeStartCountUp();
    }

    final before = tasbeehFilledDots(
      count: oldWidget.count,
      target: oldWidget.target,
    );
    final after = tasbeehFilledDots(count: widget.count, target: widget.target);

    // One dot lands: pop it.
    if (after == before + 1 && !context.shouldReduceMotion) {
      unawaited(_pop.forward(from: 0));
    }

    // Round complete: pulse once.
    if (_isComplete && !_pulse.isAnimating && widget.count != oldWidget.count) {
      if (!context.shouldReduceMotion) unawaited(_pulse.forward(from: 0));
    }
  }

  void _maybeStartCountUp() {
    if (!widget.shouldStartCountUp) return;
    if (context.shouldReduceMotion || widget.count == 0) {
      _countUpDone = true;
      return;
    }
    unawaited(_countUp.forward(from: 0));
  }

  void _onCountUpStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    setState(() => _countUpDone = true);
    if (_isComplete && !context.shouldReduceMotion) {
      unawaited(_pulse.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _countUp.removeStatusListener(_onCountUpStatus);
    _countUp.dispose();
    _pop.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shouldReduceMotion = context.shouldReduceMotion;
    final size = AppSize.h88;

    return AnimatedBuilder(
      animation: Listenable.merge([_countUp, _pop, _pulse]),
      builder: (context, _) {
        final raw = _countUpDone
            ? widget.count
            : (widget.count * Curves.easeOutCubic.transform(_countUp.value))
                  .round();
        final display = widget.target == null
            ? tasbeehFreeModeCount(raw)
            : raw;
        final filled = tasbeehFilledDots(count: display, target: widget.target);

        final pulse = _pulse.isAnimating
            ? math.sin(math.pi * _pulse.value)
            : 0.0;
        final popT = _pop.isAnimating
            ? Curves.easeOutBack.transform(_pop.value)
            : 1.0;
        final popScale = _pop.isAnimating
            ? AppConstants.tasbeehDotPopStart +
                  (AppConstants.tasbeehDotPopPeak -
                          AppConstants.tasbeehDotPopStart) *
                      popT -
                  (AppConstants.tasbeehDotPopPeak - 1) * popT * popT
            : 1.0;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 1 + (AppConstants.tasbeehRingPulse - 1) * pulse,
                child: CustomPaint(
                  size: Size(size, size),
                  painter: TasbeehDotRingPainter(
                    filled: filled,
                    popIndex: _pop.isAnimating ? filled - 1 : null,
                    popScale: popScale,
                    filledColor: context.color.primary,
                    trackColor: context.color.trackColor,
                    glow: AppConstants.tasbeehPulseGlow * pulse,
                  ),
                ),
              ),
              Transform.scale(
                scale: 1 + (AppConstants.tasbeehNumberPulse - 1) * pulse,
                child: RollingNumberText(
                  value: '$display',
                  style: AppTextStyles.font20W700Brand(context),
                  isAnimated: !shouldReduceMotion && _countUpDone,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Paints the 33-dot tasbeeh ring.
class TasbeehDotRingPainter extends CustomPainter {
  const TasbeehDotRingPainter({
    required this.filled,
    required this.filledColor,
    required this.trackColor,
    this.popIndex,
    this.popScale = 1,
    this.glow = 0,
  });

  final int filled;
  final Color filledColor;
  final Color trackColor;
  final int? popIndex;
  final double popScale;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final dot =
        (2 *
                math.pi *
                radius /
                (AppConstants.tasbeehDotCount *
                    AppConstants.tasbeehDotGapFactor))
            .clamp(AppConstants.tasbeehMinDotSize, AppConstants.tasbeehMaxDotSize);
    final ringRadius = radius - dot / 2;
    final paint = Paint()..style = PaintingStyle.fill;

    if (glow > 0) {
      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = dot
        ..color = filledColor.withValues(alpha: glow);
      canvas.drawCircle(Offset(radius, radius), ringRadius, glowPaint);
    }

    for (var i = 0; i < AppConstants.tasbeehDotCount; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / AppConstants.tasbeehDotCount;
      final center = Offset(
        radius + math.cos(angle) * ringRadius,
        radius + math.sin(angle) * ringRadius,
      );
      final isFilled = i < filled;
      paint.color = isFilled ? filledColor : trackColor;
      final scale = (popIndex != null && i == popIndex) ? popScale : 1.0;
      canvas.drawCircle(center, dot / 2 * scale, paint);
    }
  }

  @override
  bool shouldRepaint(TasbeehDotRingPainter old) =>
      old.filled != filled ||
      old.popIndex != popIndex ||
      old.popScale != popScale ||
      old.glow != glow ||
      old.filledColor != filledColor ||
      old.trackColor != trackColor;
}
