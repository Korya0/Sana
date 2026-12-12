import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:sana/core/constants/platform_support.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_constants.dart';
import 'package:sana/core/services/volume_buttons/volume_buttons_service.dart';
import 'package:sana/core/utils/app_logger.dart';

class VolumeButtonsServiceImpl implements VolumeButtonsService {
  // Creates service and registers the native callback.
  VolumeButtonsServiceImpl(this._logger, {MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel(VolumeButtonsConstants.channelName) {
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  final AppLogger _logger;
  final MethodChannel _channel;

  Future<void> _pendingSetEnabled = Future<void>.value();

  // Lets tests await the fire-and-forget native enable/disable call.
  @visibleForTesting
  Future<void> get pendingSetEnabled => _pendingSetEnabled;

  ValueChanged<VolumeButtonDirection>? _onButton;

  @override
  bool get isSupported => PlatformSupport.isAndroid;

  @override
  void attach(ValueChanged<VolumeButtonDirection> onButton) {
    if (!isSupported) return;

    _onButton = onButton;
    unawaited(_pendingSetEnabled = _setEnabled(true));
  }

  @override
  void detach(ValueChanged<VolumeButtonDirection> onButton) {
    if (!identical(_onButton, onButton)) return;

    _onButton = null;
    if (!isSupported) return;

    unawaited(_pendingSetEnabled = _setEnabled(false));
  }

  // Clears the native callback and disables the bridge when attached.
  void close() {
    _channel.setMethodCallHandler(null);
    final wasAttached = _onButton != null;
    _onButton = null;
    if (!wasAttached || !isSupported) return;

    unawaited(_pendingSetEnabled = _setEnabled(false));
  }

  // Sends the native enable flag without blocking the caller.
  Future<void> _setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>(
        VolumeButtonsConstants.methodSetEnabled,
        enabled,
      );
    } on MissingPluginException catch (error, stackTrace) {
      _logger.warning(
        'VolumeButtonsService: native bridge unavailable',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    } on PlatformException catch (error, stackTrace) {
      _logger.error(
        'VolumeButtonsService: setEnabled failed',
        error: error,
        stackTrace: stackTrace,
        report: false,
      );
    }
  }

  // Handles native -> Dart volume button events.
  Future<Object?> _handleMethodCall(MethodCall call) async {
    if (call.method != VolumeButtonsConstants.methodOnVolumeButton) return null;

    final direction = switch (call.arguments) {
      VolumeButtonsConstants.directionUp => VolumeButtonDirection.up,
      VolumeButtonsConstants.directionDown => VolumeButtonDirection.down,
      _ => null,
    };
    if (direction != null) _onButton?.call(direction);
    return null;
  }
}
