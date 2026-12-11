import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_curves.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/fonts/app_text_styles.dart';
import 'package:sana/core/theme/icons/app_icons.dart';
import 'package:sana/core/utils/app_haptics.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';
import 'package:sana/core/widgets/app_inset_card.dart';
import 'package:sana/features/qibla/presentation/cubits/qibla/qibla_state.dart';

class QiblaMessageCard extends StatefulWidget {
  const QiblaMessageCard({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.remainingDegrees,
    super.key,
  });

  final String title;
  final String subtitle;
  final QiblaGuidanceTone tone;

  /// Null while no compass heading is available; the card then shows a
  /// neutral icon instead of a misleading `0°`.
  final int? remainingDegrees;

  @override
  State<QiblaMessageCard> createState() => _QiblaMessageCardState();
}

class _QiblaMessageCardState extends State<QiblaMessageCard> {
  late String _displayedTitle;
  late String _displayedSubtitle;
  late QiblaGuidanceTone _displayedTone;
  int _leadingEpoch = 0;
  int _textEpoch = 0;
  DateTime _lastTextChangeTime = DateTime.fromMillisecondsSinceEpoch(0);
  Timer? _pendingTextTimer;

  @override
  void initState() {
    super.initState();
    _displayedTitle = widget.title;
    _displayedSubtitle = widget.subtitle;
    _displayedTone = widget.tone;
  }

  @override
  void didUpdateWidget(QiblaMessageCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.tone != widget.tone &&
        (widget.tone == QiblaGuidanceTone.success ||
            widget.tone == QiblaGuidanceTone.error)) {
      unawaited(AppHaptics.doubleTapImpact());
    }

    if (oldWidget.tone != widget.tone) {
      _leadingEpoch++;
    }

    if (widget.title != _displayedTitle ||
        widget.subtitle != _displayedSubtitle ||
        widget.tone != _displayedTone) {
      _scheduleTextUpdate();
    }
  }

  void _scheduleTextUpdate() {
    final now = DateTime.now();
    final elapsed = now.difference(_lastTextChangeTime);
    const throttle = AppDurations.ms300;

    if (elapsed >= throttle) {
      _pendingTextTimer?.cancel();
      _pendingTextTimer = null;
      _applyLatestText(now);
      return;
    }

    _pendingTextTimer?.cancel();
    _pendingTextTimer = Timer(throttle - elapsed, () {
      if (!mounted) return;
      _applyLatestText(DateTime.now());
    });
  }

  void _applyLatestText(DateTime timestamp) {
    setState(() {
      if (_displayedTitle != widget.title) {
        _textEpoch++;
      }
      _displayedTitle = widget.title;
      _displayedSubtitle = widget.subtitle;
      _displayedTone = widget.tone;
      _lastTextChangeTime = timestamp;
    });
  }

  Color _resolveBarColor(BuildContext context, QiblaGuidanceTone tone) =>
      switch (tone) {
        QiblaGuidanceTone.success => context.color.iconBrand,
        QiblaGuidanceTone.error => context.color.errorText,
        QiblaGuidanceTone.normal => context.color.iconDisabled,
      };

  @override
  void dispose() {
    _pendingTextTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barColor = _resolveBarColor(context, widget.tone);

    return AppInsetCard(
      width: double.infinity,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          // Content
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSize.p24,
              end: AppSize.p16,
              top: AppSize.p16,
              bottom: AppSize.p16,
            ),
            child: Row(
              children: [
                // Leading icon or degrees
                _LeadingSlot(
                  tone: widget.tone,
                  remainingDegrees: widget.remainingDegrees,
                  transitionEpoch: _leadingEpoch,
                ),
                AppGap.w(AppSize.p12),
                // Message text
                Expanded(
                  child: _MessageText(
                    title: _displayedTitle,
                    subtitle: _displayedSubtitle,
                    tone: _displayedTone,
                    transitionEpoch: _textEpoch,
                  ),
                ),
              ],
            ),
          ),
          // Side bar
          PositionedDirectional(
            top: AppConstants.progressStart,
            bottom: AppConstants.progressStart,
            start: AppConstants.progressStart,
            width: AppSize.w8,
            child: _FillingBar(color: barColor),
          ),
        ],
      ),
    );
  }
}

class _FillingBar extends StatefulWidget {
  const _FillingBar({required this.color});

  final Color color;

  @override
  State<_FillingBar> createState() => _FillingBarWidgetState();
}

class _FillingBarWidgetState extends State<_FillingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Color _from;

  @override
  void initState() {
    super.initState();
    _from = widget.color;
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms400,
      value: AppConstants.progressComplete,
    );
  }

  @override
  void didUpdateWidget(_FillingBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color == widget.color) return;
    // Continue from what is showing now if a fill is still running
    _from = _controller.isCompleted
        ? oldWidget.color
        : Color.lerp(_from, oldWidget.color, _controller.value)!;
    if (context.shouldReduceMotion) {
      _controller.value = AppConstants.progressComplete;
    } else {
      unawaited(_controller.forward(from: AppConstants.progressStart));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => CustomPaint(
      size: Size(AppSize.w4, double.infinity),
      painter: _BarPainter(
        from: _from,
        to: widget.color,
        progress: AppCurves.easeOutCubic.transform(_controller.value),
      ),
    ),
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.from,
    required this.to,
    required this.progress,
  });

  final Color from;
  final Color to;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = from);
    final filled = size.height * progress;
    canvas.drawRect(
      Rect.fromLTWH(0, size.height - filled, size.width, filled),
      Paint()..color = to,
    );
  }

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.progress != progress;
}

class _LeadingSlot extends StatelessWidget {
  const _LeadingSlot({
    required this.tone,
    required this.remainingDegrees,
    required this.transitionEpoch,
  });

  final QiblaGuidanceTone tone;
  final int? remainingDegrees;
  final int transitionEpoch;

  @override
  Widget build(BuildContext context) {
    final duration = context.shouldReduceMotion
        ? Duration.zero
        : AppDurations.ms180;
    final childKey = ValueKey((tone, transitionEpoch));

    return SizedBox(
      width: AppSize.w72,
      height: AppSize.h52,
      child: Center(
        child: AnimatedSwitcher(
          duration: duration,
          child: switch (tone) {
            QiblaGuidanceTone.success => _FacingCheckmark(
              key: childKey,
            ),
            QiblaGuidanceTone.error => Icon(
              AppIcons.error,
              key: childKey,
              size: AppSize.icon40,
              color: context.color.errorText,
            ),
            QiblaGuidanceTone.normal =>
              remainingDegrees == null
                  ? Icon(
                      AppIcons.compass,
                      key: childKey,
                      size: AppSize.icon40,
                      color: context.color.iconDisabled,
                    )
                  : Directionality(
                      key: childKey,
                      textDirection: TextDirection.ltr,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          AppStrings.qiblaDegreesLabel(remainingDegrees!),
                          style: AppTextStyles.font48W800Primary(context),
                        ),
                      ),
                    ),
          },
        ),
      ),
    );
  }
}

class _FacingCheckmark extends StatefulWidget {
  const _FacingCheckmark({super.key});

  @override
  State<_FacingCheckmark> createState() => _FacingCheckmarkWidgetState();
}

class _FacingCheckmarkWidgetState extends State<_FacingCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.ms200,
    );
    unawaited(_controller.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.shouldReduceMotion) {
      _controller.value = AppConstants.progressComplete;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale:
        Tween<double>(
          begin: AppConstants.helpCheckmarkStartScale,
          end: AppConstants.scaleNormal,
        ).animate(
          CurvedAnimation(parent: _controller, curve: AppCurves.easeOutBack),
        ),
    child: Icon(
      AppIcons.checkCircle,
      size: AppSize.icon40,
      color: context.color.iconBrand,
    ),
  );
}

class _MessageText extends StatelessWidget {
  const _MessageText({
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.transitionEpoch,
  });

  final String title;
  final String subtitle;
  final QiblaGuidanceTone tone;
  final int transitionEpoch;

  @override
  Widget build(BuildContext context) {
    final duration = context.shouldReduceMotion
        ? Duration.zero
        : AppDurations.ms180;
    final titleStyle = switch (tone) {
      QiblaGuidanceTone.success => AppTextStyles.font16W700Brand(context),
      QiblaGuidanceTone.error => AppTextStyles.font16W700Error(context),
      QiblaGuidanceTone.normal => AppTextStyles.font16W700Primary(context),
    };

    return AnimatedSwitcher(
      duration: duration,
      child: Column(
        key: ValueKey((title, transitionEpoch)),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: titleStyle,
          ),
          AppGap.h(AppSize.p4),
          // Subtitle
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.font14W500Secondary(context),
          ),
        ],
      ),
    );
  }
}
