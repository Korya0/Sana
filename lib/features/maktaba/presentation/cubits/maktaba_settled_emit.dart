import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sana/core/utils/delayed_loading_mixin.dart';

/// Emits settled states and drops any pending loading timer.
mixin MaktabaSettledEmitMixin<S> on Cubit<S>, DelayedLoadingMixin<S> {
  // Emits a settled state and drops any pending loading timer.
  void emitSettled(S next) {
    cancelLoading();
    if (!isClosed) emit(next);
  }
}
