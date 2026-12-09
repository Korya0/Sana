import 'package:flutter/services.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_schedule_request.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source.dart';

class DhikrRepeatSchedulerDataSourceImpl
    implements DhikrRepeatSchedulerDataSource {
  const DhikrRepeatSchedulerDataSourceImpl([
    MethodChannel channel = const MethodChannel(
      DhikrRepeatConstants.methodChannel,
    ),
  ]) : _channel = channel;

  final MethodChannel _channel;

  // Sync
  @override
  Future<DateTime?> sync(DhikrRepeatScheduleRequest request) async {
    final result = await _channel.invokeMethod<Object?>(
      DhikrRepeatConstants.methodSync,
      request.toMap(),
    );
    if (result is int && result > 0) {
      return DateTime.fromMillisecondsSinceEpoch(result);
    }
    return null;
  }

  // Cancel
  @override
  Future<void> cancel() =>
      _channel.invokeMethod<void>(DhikrRepeatConstants.methodCancel);

  // Preview
  @override
  Future<void> preview(String soundKey) => _channel.invokeMethod<void>(
    DhikrRepeatConstants.methodPreview,
    soundKey,
  );

  // Stop preview
  @override
  Future<void> stopPreview() =>
      _channel.invokeMethod<void>(DhikrRepeatConstants.methodStopPreview);
}
