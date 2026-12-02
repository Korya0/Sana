import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Restores and remembers the scroll position of a lazily built list.
///
/// A [ScrollView] only knows the extent of the children it has built so far,
/// so a deep saved offset may be unreachable in a single jump. This retries
/// across frames, walking the list towards the target until it can be reached.
/// It also keeps the last known offset, which stays valid after the scroll
/// view detaches, so leaving a page never overwrites a good position with 0.
class MaktabaScrollRestorer {
  MaktabaScrollRestorer(this._controller);

  final ScrollController _controller;

  // A book can be long, but walking hundreds of screens would be unusable;
  // the stable-extent guard below normally stops far earlier for short books.
  static const int _maxAttempts = 300;
  static const int _maxStableFrames = 8;
  static const double _tolerance = 0.5;

  double? _target;
  double? _lastOffset;
  double _lastMax = -1;
  int _attempts = 0;
  int _stableFrames = 0;

  // True while the saved offset is still being reached.
  bool get isRestoring => _target != null;

  // The last offset seen while attached, or null before the first layout.
  double? get lastOffset {
    if (_controller.hasClients) _lastOffset = _controller.offset;
    return _lastOffset;
  }

  // Keeps the offset from scroll notifications, while the view is attached.
  void remember(double offset) {
    _lastOffset = offset;
  }

  // Jumps to [offset], retrying while the lazy list grows towards it.
  void restore(double offset) {
    if (offset <= 0) {
      resetToTop();
      return;
    }
    _target = offset;
    _attempts = 0;
    _stableFrames = 0;
    _lastMax = -1;
    _schedule();
  }

  // Starts a new section at the top.
  void resetToTop() {
    cancel();
    _lastOffset = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_controller.hasClients) return;
      _controller.jumpTo(0);
    });
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  // Stops a pending restore; the stored position stays untouched.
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
