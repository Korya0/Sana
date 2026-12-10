import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_schedule_request.dart';

/// Pushes the reminder chain to the native scheduler.
abstract interface class SalawatRepeatSchedulerDataSource {
  /// Pushes the request to the native chain and returns the next firing.
  Future<DateTime?> sync(SalawatRepeatScheduleRequest request);

  /// Cancels the native chain.
  Future<void> cancel();

  /// Shows one confirmation notification right away, with the chosen sound.
  Future<bool> confirm(SalawatRepeatScheduleRequest request);

  /// Plays one bundled sound inside the screen; false when it is missing.
  Future<bool> preview(String soundKey);

  /// Stops the preview.
  Future<void> stopPreview();
}
