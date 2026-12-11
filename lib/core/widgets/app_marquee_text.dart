import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/utils/context_extension.dart';
import 'package:sana/core/widgets/app_gap.dart';

class AppMarqueeText extends StatefulWidget {
  const AppMarqueeText({
    required this.text,
    required this.style,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final String text;
  final TextStyle style;

  /// Used only while the text fits; a scrolling line always starts at its
  /// leading edge.
  final TextAlign textAlign;

  @override
  State<AppMarqueeText> createState() => _AppMarqueeTextState();
}

class _AppMarqueeTextState extends State<AppMarqueeText> {
  double? _textWidth;
  String? _cachedText;
  TextStyle? _cachedStyle;
  TextDirection? _cachedDirection;
  TextScaler? _cachedScaler;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measureIfStale();
  }

  @override
  void didUpdateWidget(covariant AppMarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _measureIfStale();
    }
  }

  bool _isStale(BuildContext context) {
    if (_textWidth == null) return true;
    final mergedStyle = DefaultTextStyle.of(context).style.merge(widget.style);
    return _cachedText != widget.text ||
        _cachedStyle != mergedStyle ||
        _cachedDirection != Directionality.of(context) ||
        _cachedScaler != MediaQuery.textScalerOf(context);
  }

  void _measureIfStale() {
    if (!_isStale(context)) return;
    _measure(context);
  }

  // Width of one unbroken line, shaped and scaled like the rendered text.
  void _measure(BuildContext context) {
    final mergedStyle = DefaultTextStyle.of(context).style.merge(widget.style);
    final direction = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: mergedStyle),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: AppConstants.maxOneLine,
    )..layout();
    final width = painter.width;
    painter.dispose();

    _cachedText = widget.text;
    _cachedStyle = mergedStyle;
    _cachedDirection = direction;
    _cachedScaler = textScaler;
    _textWidth = width;
  }

  @override
  Widget build(BuildContext context) {
    if (context.shouldReduceMotion) {
      return Text(
        widget.text,
        textAlign: widget.textAlign,
        maxLines: AppConstants.maxOneLine,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    if (_textWidth == null) _measure(context);
    final textWidth = _textWidth ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final scrolls =
            constraints.hasBoundedWidth &&
            constraints.maxWidth > 0 &&
            textWidth > constraints.maxWidth;

        if (!scrolls) {
          return Text(
            widget.text,
            textAlign: widget.textAlign,
            maxLines: AppConstants.maxOneLine,
            overflow: TextOverflow.ellipsis,
            style: widget.style,
          );
        }

        return _MarqueeScroller(
          text: widget.text,
          style: widget.style,
          contentWidth: textWidth,
          viewportWidth: constraints.maxWidth,
        );
      },
    );
  }
}

class _MarqueeScroller extends StatefulWidget {
  const _MarqueeScroller({
    required this.text,
    required this.style,
    required this.contentWidth,
    required this.viewportWidth,
  });

  final String text;
  final TextStyle style;
  final double contentWidth;
  final double viewportWidth;

  @override
  State<_MarqueeScroller> createState() => _MarqueeScrollerWidgetState();
}

class _MarqueeScrollerWidgetState extends State<_MarqueeScroller>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final _controller = AnimationController(vsync: this)
    ..addListener(_onTick);
  double _pauseFraction = 0;

  double get _gap => widget.viewportWidth * AppConstants.marqueeBlankRatio;

  double get _cycle => widget.contentWidth + _gap;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant _MarqueeScroller oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentWidth != widget.contentWidth ||
        oldWidget.viewportWidth != widget.viewportWidth) {
      _start();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // One loop = pause + linear travel of one cycle.
  void _start() {
    final pauseMs = AppDurations.s2.inMilliseconds;
    final travelMs = (_cycle / AppConstants.marqueeSpeedPxPerSecond * 1000)
        .round();
    final safeTravelMs = travelMs < 1 ? 1 : travelMs;

    _pauseFraction = pauseMs / (pauseMs + safeTravelMs);
    _controller
      ..value = AppConstants.progressStart
      ..duration = Duration(milliseconds: pauseMs + safeTravelMs)
      ..repeat();
  }

  void _onTick() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    final t = ((_controller.value - _pauseFraction) / (1 - _pauseFraction))
        .clamp(AppConstants.progressStart, AppConstants.progressComplete);
    _scroll.jumpTo(t * _cycle);
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Two copies + one cycle = seamless wrap
          _MarqueeLabel(text: widget.text, style: widget.style),
          AppGap.w(_gap),
          ExcludeSemantics(
            child: _MarqueeLabel(text: widget.text, style: widget.style),
          ),
        ],
      ),
    ),
  );
}

class _MarqueeLabel extends StatelessWidget {
  const _MarqueeLabel({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: AppConstants.maxOneLine,
    softWrap: false,
    overflow: TextOverflow.visible,
    style: style,
  );
}
