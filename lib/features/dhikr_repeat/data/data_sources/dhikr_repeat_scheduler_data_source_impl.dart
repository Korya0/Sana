import 'package:flutter/services.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_schedule_request.dart';
import 'package:sana/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source.dart';

/// Scheduler data source over the native method channel.
class DhikrRepeatSchedulerDataSourceImpl
    implements DhikrRepeatSchedulerDataSource {
  // Creates data source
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

  // Confirmation
  @override
  Future<bool> confirm(DhikrRepeatScheduleRequest request) async {
    final shown = await _channel.invokeMethod<bool>(
      DhikrRepeatConstants.methodConfirm,
      request.toMap(),
    );
    return shown ?? false;
  }

  // Preview
  @override
  Future<bool> preview(String soundKey) async {
    final played = await _channel.invokeMethod<bool>(
      DhikrRepeatConstants.methodPreview,
      soundKey,
    );
    return played ?? false;
  }

  // Stop preview
  @override
  Future<void> stopPreview() =>
      _channel.invokeMethod<void>(DhikrRepeatConstants.methodStopPreview);
}
