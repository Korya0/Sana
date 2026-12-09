import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:sana/features/maktaba/presentation/utils/maktaba_scroll_restore_walker.dart';

/// Restores and remembers the scroll position of a lazily built list.
///
/// A [ScrollView] only knows the extent of the children it has built so far,
/// so a deep saved offset may be unreachable in a single jump. This retries
/// across frames, walking the list towards the target until it can be reached.
/// It also keeps the last known offset, which stays valid after the scroll
/// view detaches, so leaving a page never overwrites a good position with 0.
class MaktabaScrollRestorer {
  MaktabaScrollRestorer(this._controller)
    : _walker = MaktabaScrollRestoreWalker(_controller);

  final ScrollController _controller;
  final MaktabaScrollRestoreWalker _walker;

  double? _lastOffset;

  // True while the saved offset is still being reached.
  bool get isRestoring => _walker.isWalking;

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
    _walker.start(offset);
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
    _walker.cancel();
  }
}
