import 'package:flutter/foundation.dart';

enum VolumeButtonDirection { up, down }

abstract interface class VolumeButtonsService {
  // Whether this platform can intercept volume buttons.
  bool get isSupported;

  // Starts listening with one active handler.
  void attach(ValueChanged<VolumeButtonDirection> onButton);

  // Stops listening only when the caller still owns the handler.
  void detach(ValueChanged<VolumeButtonDirection> onButton);
}
