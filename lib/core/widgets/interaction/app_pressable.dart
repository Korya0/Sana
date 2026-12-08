import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_constants.dart';
import 'package:sana/core/constants/app_durations.dart';
import 'package:sana/core/constants/app_sizes.dart';
import 'package:sana/core/utils/app_logger.dart';

class AppPressable extends StatefulWidget {
  const AppPressable({
    required this.onPressed,
    required this.child,
    super.key,
    this.onLongPress,
    this.enabled = true,
    this.semanticButton = true,
    this.semanticLabel,
    this.semanticValue,
    this.excludeChildSemantics = false,
    this.disabledOpacity = AppConstants.opacityFull,
    this.fadeOpacity = AppConstants.opacityPressed,
    this.fadeIn = AppDurations.ms70,
    this.fadeOut = AppDurations.ms150,
    this.minVisible = AppDurations.ms100,
    this.tapCooldown = Duration.zero,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final Widget child;
  final bool enabled;
  final bool semanticButton;
  final String? semanticLabel;

  /// Spoken value of the semantic node, e.g. a counter's current count.
  final String? semanticValue;
  final bool excludeChildSemantics;
  final double disabledOpacity;
  final double fadeOpacity;
  final Duration fadeIn;
  final Duration fadeOut;
  final Duration minVisible;
  final Duration tapCooldown;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  bool _pressed = false;
  DateTime? _pressStart;
  Timer? _pendingTimer;
  Timer? _cooldownTimer;
  final Set<int> _pointers = {};
  bool _isMultiTouch = false;
  bool _isCoolingDown = false;
  bool _blockedByCooldown = false;

  bool get _canTap => widget.enabled && widget.onPressed != null;
  bool get _canLongPress => widget.enabled && widget.onLongPress != null;
  bool get _isEnabled => _canTap || _canLongPress;

  @override
  void dispose() {
    _pendingTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_pointers.isEmpty && _pressStart == null && _pendingTimer == null) {
      _isMultiTouch = false;
    }
    _pointers.add(event.pointer);
    if (_pointers.length > 1) _isMultiTouch = true;
  }

  void _handlePointerUp(PointerEvent event) {
    _pointers.remove(event.pointer);
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_canTap) return;

    // A new tap arrived while the previous one is still in its minimum
    // visible window — fire it now so rapid taps are never lost (counter).
    _flushPending();

    _blockedByCooldown = _isCoolingDown;
    _pressStart = DateTime.now();
    setState(() => _pressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_canTap || _pressStart == null) return;

    final elapsed = DateTime.now().difference(_pressStart!);
    final remaining = widget.minVisible - elapsed;

    if (remaining <= Duration.zero) {
      _complete();
      return;
    }

    _pendingTimer?.cancel();
    _pendingTimer = Timer(remaining, _complete);
  }

  void _handleTapCancel() {
    if (!_pressed) return;

    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pressStart = null;
    _blockedByCooldown = false;
    setState(() => _pressed = false);
  }

  void _handleLongPress() {
    if (!_canLongPress) return;

    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pressStart = null;

    if (_isMultiTouch) {
      _isMultiTouch = false;
      if (mounted) setState(() => _pressed = false);
      return;
    }

    setState(() => _pressed = false);
    _logPress(isLongPress: true);
    (widget.onLongPress ?? widget.onPressed)?.call();
  }

  void _complete() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pressStart = null;

    final blocked = _isMultiTouch || _blockedByCooldown;
    _isMultiTouch = false;
    _blockedByCooldown = false;

    if (mounted) setState(() => _pressed = false);
    if (blocked) return;

    _startCooldown();
    _logPress();
    widget.onPressed?.call();
  }

  void _logPress({bool isLongPress = false}) {
    if (!widget.semanticButton) return;
    final label = widget.semanticLabel;
    final prefix = isLongPress ? 'longPress: ' : '';
    const AppLogger().button(
      label != null && label.isNotEmpty ? '$prefix$label' : '${prefix}tap',
    );
  }

  void _startCooldown() {
    if (widget.tapCooldown == Duration.zero) return;

    _cooldownTimer?.cancel();
    _isCoolingDown = true;
    _cooldownTimer = Timer(widget.tapCooldown, () => _isCoolingDown = false);
  }

  void _flushPending() {
    if (_pendingTimer == null) return;

    _complete();
  }

  // Screen readers and keyboard activation share this path.
  void _activate() {
    if (!_canTap) return;

    _flushPending();
    _blockedByCooldown = _isCoolingDown;
    _pressStart = DateTime.now();
    setState(() => _pressed = true);
    _pendingTimer = Timer(widget.minVisible, _complete);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _isEnabled;
    final opacity = enabled
        ? (_pressed ? widget.fadeOpacity : AppConstants.opacityFull)
        : widget.disabledOpacity;

    return Semantics(
      button: widget.semanticButton,
      enabled: enabled,
      label: widget.semanticLabel,
      value: widget.semanticValue,
      onTap: _canTap ? _activate : null,
      onLongPress: _canLongPress ? _handleLongPress : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) {
              _activate();
              return null;
            },
          ),
        },
        child: Listener(
          onPointerDown: _handlePointerDown,
          onPointerUp: _handlePointerUp,
          onPointerCancel: _handlePointerUp,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: _canTap ? _handleTapDown : null,
            onTapUp: _canTap ? _handleTapUp : null,
            onTapCancel: _canTap ? _handleTapCancel : null,
            onLongPress: _canLongPress ? _handleLongPress : null,
            child: AnimatedOpacity(
              opacity: opacity,
              duration: _pressed ? widget.fadeIn : widget.fadeOut,
              curve: Curves.easeOut,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: math.max(AppSize.h48, AppConstants.minTapTarget),
                  minHeight: math.max(AppSize.h48, AppConstants.minTapTarget),
                ),
                child: widget.excludeChildSemantics
                    ? ExcludeSemantics(child: widget.child)
                    : widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
