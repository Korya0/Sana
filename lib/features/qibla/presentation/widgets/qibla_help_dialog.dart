import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/buttons/app_button.dart';
import 'package:sana/core/widgets/buttons/app_icon_button.dart';
import 'package:sana/features/qibla/presentation/widgets/compass/qibla_compass.dart'
    as compass_widget;

class QiblaHelpDialog extends StatefulWidget {
  const QiblaHelpDialog({super.key});

  // Shows dialog with scale and fade transition
  static Future<void> show(BuildContext context) {
    final reduceMotion = context.reduceMotion;

    return Navigator.of(context, rootNavigator: true).push<void>(
      _QiblaDialogRoute(
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        forwardDuration: reduceMotion
            ? Duration.zero
            : AppConstants.animationFast200ms,
        reverseDuration: reduceMotion
            ? Duration.zero
            : AppConstants.qiblaDialogClose150ms,
      ),
    );
  }

  @override
  State<QiblaHelpDialog> createState() => _QiblaHelpDialogState();
}

class _QiblaHelpDialogState extends State<QiblaHelpDialog> {
  static const _stepTexts = [
    AppStrings.qiblaHelpStepFlat,
    AppStrings.qiblaHelpStepRotate,
    AppStrings.qiblaHelpStepFacing,
  ];

  int _page = 0;

  bool get _isLast => _page == AppConstants.qiblaHelpPageCount - 1;

  // Next page
  void _next() {
    if (_isLast) return;
    setState(() => _page++);
  }

  void _close() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final dotDuration = context.reduceMotion
        ? Duration.zero
        : AppConstants.animationFast200ms;
    final fadeDuration = context.reduceMotion
        ? Duration.zero
        : AppConstants.qiblaCrossFade180ms;

    return Dialog(
      backgroundColor: color.secondaryScaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.r16),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: AppSize.p24),
      child: Padding(
        padding: EdgeInsets.all(AppSize.p16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.qiblaHelpTitle,
                    style: AppTextStyles.font16W700Primary(context),
                  ),
                ),
                AppIconButton(
                  icon: AppIcons.close,
                  tooltip: AppStrings.close,
                  onPressed: _close,
                ),
              ],
            ),
            AppGap.h(AppSize.p8),

            // Illustration
            Container(
              height: AppSize.qiblaHelpIllustrationHeight,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(AppSize.r16),
                border: Border.all(
                  color: color.dividerColor,
                  width: AppSize.borderWidth,
                ),
              ),
              child: AnimatedSwitcher(
                duration: fadeDuration,
                child: switch (_page) {
                  0 => _FlatPhoneIllustration(
                    key: const ValueKey(0),
                    size: AppSize.qiblaHelpIllustrationSize,
                  ),
                  1 => _RotatingPhoneIllustration(
                    key: const ValueKey(1),
                    size: AppSize.qiblaHelpIllustrationSize,
                  ),
                  _ => _FacingPhoneIllustration(
                    key: const ValueKey(2),
                    size: AppSize.qiblaHelpIllustrationSize,
                  ),
                },
              ),
            ),
            AppGap.h(AppSize.p16),

            // Step text
            SizedBox(
              height: AppSize.qiblaHelpTextHeight,
              child: AnimatedSwitcher(
                duration: fadeDuration,
                child: Text(
                  _stepTexts[_page],
                  key: ValueKey(_page),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.font14W500Primary(context),
                ),
              ),
            ),

            // Progress dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < AppConstants.qiblaHelpPageCount; i++)
                  AnimatedContainer(
                    duration: dotDuration,
                    width: i == _page
                        ? AppSize.qiblaHelpDotActiveWidth
                        : AppSize.qiblaHelpDotSize,
                    height: AppSize.qiblaHelpDotSize,
                    margin: EdgeInsets.symmetric(horizontal: AppSize.p4),
                    decoration: BoxDecoration(
                      color: i == _page ? color.iconBrand : color.dividerColor,
                      borderRadius: BorderRadius.circular(
                        AppSize.circularRadius,
                      ),
                    ),
                  ),
              ],
            ),
            AppGap.h(AppSize.p16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: _isLast
                        ? AppStrings.qiblaHelpGotIt
                        : AppStrings.qiblaHelpNext,
                    onPressed: _isLast ? _close : _next,
                  ),
                ),
                if (!_isLast) ...[
                  AppGap.w(AppSize.p12),
                  Expanded(
                    child: AppButton(
                      label: AppStrings.qiblaHelpSkip,
                      variant: AppButtonVariant.secondary,
                      onPressed: _close,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({
    required this.width,
    this.screen,
    this.alpha = AppConstants.opacityFull,
  });

  static const _heightRatio = 1.95;
  static const _cornerRatio = 0.18;
  static const _frameRatio = 0.055;
  static const _slotWidthRatio = 0.3;
  static const _slotHeightRatio = 0.05;
  static const _slotTopRatio = 0.08;

  final double width;
  final Widget? screen;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final edge = context.color.iconNeutral.withValues(alpha: alpha);
    final fill = context.color.scaffoldBackgroundColor.withValues(alpha: alpha);

    return Container(
      width: width,
      height: width * _heightRatio,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(width * _cornerRatio),
        border: Border.all(color: edge, width: width * _frameRatio),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Screen
          ?screen,

          // Speaker slot
          Positioned(
            top: width * _slotTopRatio,
            child: Container(
              width: width * _slotWidthRatio,
              height: width * _slotHeightRatio,
              decoration: BoxDecoration(
                color: edge,
                borderRadius: BorderRadius.circular(AppSize.circularRadius),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlatPhoneIllustration extends StatefulWidget {
  const _FlatPhoneIllustration({required this.size, super.key});

  final double size;

  @override
  State<_FlatPhoneIllustration> createState() => _FlatPhoneIllustrationState();
}

class _FlatPhoneIllustrationState extends State<_FlatPhoneIllustration>
    with SingleTickerProviderStateMixin {
  static const _surfaceWidthRatio = 0.94;
  static const _surfaceHeightRatio = 0.8;
  static const _phoneWidthRatio = 0.3;
  static const _iconRatio = 0.15;
  static const _tilt = -0.22;
  static const _shadowAlpha = 0.22;
  static const _shadowBlur = 14.0;
  static const _shadowOffsetX = 5.0;
  static const _shadowOffsetY = 8.0;

  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.animationSlow400ms,
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    unawaited(_controller.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.value = AppConstants.progressComplete;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.color;
    final size = widget.size;

    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Container(
          width: size * _surfaceWidthRatio,
          height: size * _surfaceHeightRatio,
          decoration: BoxDecoration(
            color: color.surfaceSelected,
            borderRadius: BorderRadius.circular(AppSize.r18),
            border: Border.all(
              color: color.dividerColor,
              width: AppSize.borderWidth,
            ),
          ),
          child: Center(
            child: AnimatedBuilder(
              animation: _progress,
              builder: (context, child) {
                final t = _progress.value;
                final scale =
                    AppConstants.qiblaHelpPhoneStartScale +
                    (AppConstants.scaleNormal -
                            AppConstants.qiblaHelpPhoneStartScale) *
                        t;

                return Transform.scale(
                  scale: scale,
                  child: Transform.rotate(
                    angle: _tilt,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSize.r16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColorsCommon.black.withValues(
                              alpha: _shadowAlpha * t,
                            ),
                            blurRadius: _shadowBlur * t,
                            offset: Offset(
                              _shadowOffsetX * t,
                              _shadowOffsetY * t,
                            ),
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  ),
                );
              },
              child: _PhoneFrame(
                width: size * _phoneWidthRatio,
                screen: Icon(
                  AppIcons.compass,
                  size: size * _iconRatio,
                  color: color.iconBrand,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RotatingPhoneIllustration extends StatefulWidget {
  const _RotatingPhoneIllustration({required this.size, super.key});

  final double size;

  @override
  State<_RotatingPhoneIllustration> createState() =>
      _RotatingPhoneIllustrationState();
}

class _RotatingPhoneIllustrationState extends State<_RotatingPhoneIllustration>
    with SingleTickerProviderStateMixin {
  static const _phoneWidthRatio = 0.26;
  static const _iconRatio = 0.6;
  static const _ghostAngle = 0.7;
  static const _ghostOpacity = 0.22;
  static const _maxSweepRadians = 40 * math.pi / 180;
  static const _arrowFadeEnd = 0.2;

  late final AnimationController _controller;
  int _completedCycles = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.qiblaHelpRotate1600ms,
    )..addStatusListener(_onStatusChanged);
    unawaited(_controller.forward());
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    _completedCycles++;
    if (_completedCycles < AppConstants.qiblaHelpRotateCycles &&
        !context.reduceMotion) {
      unawaited(_controller.forward(from: AppConstants.progressStart));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _completedCycles = AppConstants.qiblaHelpRotateCycles;
      _controller.value = AppConstants.progressComplete;
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final width = size * _phoneWidthRatio;
    final brandColor = context.color.iconBrand;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final angle = context.reduceMotion
              ? AppConstants.progressStart
              : math.sin(t * 2 * math.pi) * _maxSweepRadians;
          final arrowAlpha = (_completedCycles > 0 || context.reduceMotion)
              ? AppConstants.opacityFull
              : (t / _arrowFadeEnd).clamp(
                  AppConstants.progressStart,
                  AppConstants.opacityFull,
                );

          return Stack(
            alignment: Alignment.center,
            children: [
              // Turn arrows
              CustomPaint(
                size: Size(size, size),
                painter: _TurnArrowsPainter(
                  brandColor.withValues(alpha: arrowAlpha),
                ),
              ),

              // Ghost positions
              Transform.rotate(
                angle: -_ghostAngle,
                child: _PhoneFrame(width: width, alpha: _ghostOpacity),
              ),
              Transform.rotate(
                angle: _ghostAngle,
                child: _PhoneFrame(width: width, alpha: _ghostOpacity),
              ),

              // Phone
              Transform.rotate(
                angle: angle,
                child: child,
              ),
            ],
          );
        },
        child: _PhoneFrame(
          width: width,
          screen: Icon(
            AppIcons.compass,
            size: width * _iconRatio,
            color: brandColor,
          ),
        ),
      ),
    );
  }
}

class _TurnArrowsPainter extends CustomPainter {
  const _TurnArrowsPainter(this.color);

  static const _stroke = 5.0;
  static const _inset = 6.0;
  static const _startAngle = -2.2;
  static const _sweep = 1.5;
  static const _headLength = 11.0;
  static const _headSide = 9.0;
  static const _headSpread = 2.3;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - _inset;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color;

    void arrow() {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _startAngle,
        _sweep,
        false,
        line,
      );
      const end = _startAngle + _sweep;
      final tip =
          center + Offset(radius * math.cos(end), radius * math.sin(end));
      const dir = end + math.pi / 2;
      Offset point(double length, double angle) =>
          tip + Offset(length * math.cos(angle), length * math.sin(angle));
      canvas.drawPath(
        Path()
          ..moveTo(point(_headLength, dir).dx, point(_headLength, dir).dy)
          ..lineTo(
            point(_headSide, dir + _headSpread).dx,
            point(_headSide, dir + _headSpread).dy,
          )
          ..lineTo(
            point(_headSide, dir - _headSpread).dx,
            point(_headSide, dir - _headSpread).dy,
          )
          ..close(),
        fill,
      );
    }

    arrow();

    // Opposite arrow
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(math.pi)
      ..translate(-center.dx, -center.dy);
    arrow();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TurnArrowsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _FacingPhoneIllustration extends StatefulWidget {
  const _FacingPhoneIllustration({required this.size, super.key});

  final double size;

  @override
  State<_FacingPhoneIllustration> createState() =>
      _FacingPhoneIllustrationState();
}

class _FacingPhoneIllustrationState extends State<_FacingPhoneIllustration>
    with SingleTickerProviderStateMixin {
  static const _phoneWidthRatio = 0.6;
  static const _dialRatio = 0.92;
  static const _dialTopRatio = 0.1;
  static const _qiblaBearing = 135.0;
  static const _startOffsetDegrees = 35.0;
  static const _facingThreshold = 0.92;

  late final AnimationController _controller;
  late final Animation<double> _swing;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.qiblaHelpSwing800ms,
    );
    _swing = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    unawaited(_controller.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.value = AppConstants.progressComplete;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final width = size * _phoneWidthRatio;

    return SizedBox(
      width: size,
      height: size,
      child: Center(
        child: AnimatedBuilder(
          animation: _swing,
          builder: (context, _) {
            final t = _swing.value;
            final heading =
                _qiblaBearing - _startOffsetDegrees * (1 - t);
            final isFacing = t >= _facingThreshold;

            return Stack(
              alignment: Alignment.center,
              children: [
                _PhoneFrame(
                  width: width,
                  screen: Padding(
                    padding: EdgeInsets.only(top: width * _dialTopRatio),
                    child: SizedBox(
                      width: width * _dialRatio,
                      height: width * _dialRatio,
                      child: FittedBox(
                        child: SizedBox(
                          width: AppSize.compassDiameter + AppSize.p8,
                          height: AppSize.compassDiameter + AppSize.p8,
                          child: compass_widget.QiblaCompass(
                            direction: _qiblaBearing,
                            phoneHeading: heading,
                            isFacing: isFacing,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (isFacing) const _FacingBadgeWidget(),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FacingBadgeWidget extends StatefulWidget {
  const _FacingBadgeWidget();

  @override
  State<_FacingBadgeWidget> createState() => _FacingBadgeWidgetState();
}

class _FacingBadgeWidgetState extends State<_FacingBadgeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.animationFast200ms,
    );
    unawaited(_controller.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.value = AppConstants.progressComplete;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.bottomEnd,
    child: ScaleTransition(
      scale: Tween<double>(
        begin: AppConstants.qiblaCheckmarkStartScale,
        end: AppConstants.scaleNormal,
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
      ),
      child: Container(
        padding: EdgeInsets.all(AppSize.p4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.color.secondaryScaffoldBackgroundColor,
          border: Border.all(
            color: context.color.iconBrand,
            width: AppSize.borderWidth,
          ),
        ),
        child: Icon(
          AppIcons.checkCircle,
          size: AppSize.icon24,
          color: context.color.iconBrand,
        ),
      ),
    ),
  );
}

class _QiblaDialogRoute extends RawDialogRoute<void> {
  _QiblaDialogRoute({
    required super.barrierLabel,
    required Duration forwardDuration,
    required Duration reverseDuration,
  }) : _reverseDuration = reverseDuration,
       super(
         barrierDismissible: true,
         transitionDuration: forwardDuration,
         pageBuilder: (_, _, _) => const QiblaHelpDialog(),
         transitionBuilder: (_, animation, _, child) {
           final curved = CurvedAnimation(
             parent: animation,
             curve: Curves.easeOutCubic,
             reverseCurve: Curves.easeInCubic,
           );
           return FadeTransition(
             opacity: curved,
             child: ScaleTransition(
               scale: Tween<double>(
                 begin: AppConstants.qiblaDialogStartScale,
                 end: AppConstants.scaleNormal,
               ).animate(curved),
               child: child,
             ),
           );
         },
       );

  final Duration _reverseDuration;

  @override
  Duration get reverseTransitionDuration => _reverseDuration;
}
