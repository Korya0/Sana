import 'package:flutter/services.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_schedule_request.dart';
import 'package:sana/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source.dart';

/// Scheduler data source over the native method channel.
class SalawatRepeatSchedulerDataSourceImpl
    implements SalawatRepeatSchedulerDataSource {
  // Creates data source
  const SalawatRepeatSchedulerDataSourceImpl([
    MethodChannel channel = const MethodChannel(
      SalawatRepeatConstants.methodChannel,
    ),
  ]) : _channel = channel;

  final MethodChannel _channel;

  // Sync
  @override
  Future<DateTime?> sync(SalawatRepeatScheduleRequest request) async {
    final result = await _channel.invokeMethod<Object?>(
      SalawatRepeatConstants.methodSync,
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
      _channel.invokeMethod<void>(SalawatRepeatConstants.methodCancel);

  // Confirmation
  @override
  Future<bool> confirm(SalawatRepeatScheduleRequest request) async {
    final shown = await _channel.invokeMethod<bool>(
      SalawatRepeatConstants.methodConfirm,
      request.toMap(),
    );
    return shown ?? false;
  }

  // Preview
  @override
  Future<bool> preview(String soundKey) async {
    final played = await _channel.invokeMethod<bool>(
      SalawatRepeatConstants.methodPreview,
      soundKey,
    );
    return played ?? false;
  }

  // Stop preview
  @override
  Future<void> stopPreview() =>
      _channel.invokeMethod<void>(SalawatRepeatConstants.methodStopPreview);
}
