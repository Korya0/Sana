import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Walks a lazily built list towards a saved offset across frames.
class MaktabaScrollRestoreWalker {
  MaktabaScrollRestoreWalker(this._controller);

  final ScrollController _controller;

  // A book can be long, but walking hundreds of screens would be unusable;
  // the stable-extent guard below normally stops far earlier for short books.
  static const int _maxAttempts = 300;
  static const int _maxStableFrames = 8;
  static const double _tolerance = 0.5;

  double? _target;
  double _lastMax = -1;
  int _attempts = 0;
  int _stableFrames = 0;

  // True while the saved offset is still being reached.
  bool get isWalking => _target != null;

  // Starts walking towards [offset].
  void start(double offset) {
    _target = offset;
    _attempts = 0;
    _stableFrames = 0;
    _lastMax = -1;
    _schedule();
  }

  // Stops walking; the caller's stored position stays untouched.
  void cancel() {
    _target = null;
    _attempts = 0;
    _stableFrames = 0;
    _lastMax = -1;
  }

  void _schedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryRestore());
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  void _tryRestore() {
    final target = _target;
    if (target == null) return;

    if (!_controller.hasClients) {
      if (_attempts++ < _maxAttempts) {
        _schedule();
        return;
      }
      cancel();
      return;
    }

    final position = _controller.position;
    final max = position.maxScrollExtent;
    if (target <= max + _tolerance) {
      _controller.jumpTo(target > max ? max : target);
      cancel();
      return;
    }

    // The saved offset is beyond the built content: move to the current end
    // so the next frame lays out more items. Stop when the extent stops
    // growing, meaning the whole list is now built.
    _attempts++;
    if (max > _lastMax + _tolerance) {
      _lastMax = max;
      _stableFrames = 0;
    } else if (++_stableFrames >= _maxStableFrames ||
        _attempts >= _maxAttempts) {
      _controller.jumpTo(max);
      cancel();
      return;
    }
    if (max > position.pixels) _controller.jumpTo(max);
    _schedule();
  }
}
