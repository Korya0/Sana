import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

/// Avoids flashing a loading state for work that finishes quickly.
///
/// The loading state is emitted only when the operation is still running after
/// [loadingDelay], so a device-only read goes straight to its result while a
/// slower download still gets a spinner.
mixin DelayedLoadingMixin<T> on Cubit<T> {
  static const loadingDelay = Duration(milliseconds: 300);

  Timer? _loadingTimer;

  /// Shows [loading] after [loadingDelay] unless [cancelLoading] is called.
  void scheduleLoading(T loading) {
    _loadingTimer?.cancel();
    _loadingTimer = Timer(loadingDelay, () {
      if (!isClosed) emit(loading);
    });
  }

  /// Cancels a pending loading state, e.g. when the result arrives first.
  void cancelLoading() {
    _loadingTimer?.cancel();
    _loadingTimer = null;
  }

  @override
  Future<void> close() async {
    cancelLoading();
    return super.close();
  }
}
