import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_schedule_request.dart';

abstract interface class DhikrRepeatSchedulerDataSource {
  /// Pushes the request to the native chain and returns the next firing.
  Future<DateTime?> sync(DhikrRepeatScheduleRequest request);

  /// Cancels the native chain.
  Future<void> cancel();

  /// Plays one bundled sound inside the screen.
  Future<void> preview(String soundKey);

  /// Stops the preview.
  Future<void> stopPreview();
}
