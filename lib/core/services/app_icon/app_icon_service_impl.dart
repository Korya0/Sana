import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/utils/app_logger.dart';

class AppIconServiceImpl implements AppIconService {
  AppIconServiceImpl({
    required AppIconPlatform platform,
    required AppLogger logger,
  }) : _platform = platform,
       _logger = logger;

  final AppIconPlatform _platform;
  final AppLogger _logger;

  bool _isSwitching = false;
  AppIconVariant? _pendingVariant;

  @override
  bool get isSupported => _platform.isSupported;

  // Switches the enabled launcher alias; one switch runs at a time.
  // A variant requested while a switch is running replaces any earlier
  // pending request and is applied once the running switch finishes.
  @override
  Future<Result<void>> apply(AppIconVariant variant) async {
    if (!isSupported) return const Success<void>(null);

    if (_isSwitching) {
      _pendingVariant = variant;
      return const Success<void>(null);
    }

    _isSwitching = true;
    var currentVariant = variant;
    try {
      while (true) {
        try {
          await _platform.setVariant(currentVariant);
        } on Object catch (error, stackTrace) {
          if (error is MissingPluginException) {
            _logger.warning(
              'AppIconService: native bridge unavailable',
              error: error,
              stackTrace: stackTrace,
              report: false,
            );
            return const Success<void>(null);
          }
          _logger.error(
            'AppIconService: switch variant failed',
            error: error,
            stackTrace: stackTrace,
            report: false,
          );
          return FailureResult<void>(
            error is PlatformException
                ? const GeneralFailure(message: AppStrings.appIconSwitchError)
                : const UnknownFailure(
                    message: AppStrings.appIconSwitchError,
                  ),
          );
        }

        final pendingVariant = _pendingVariant;
        _pendingVariant = null;
        if (pendingVariant == null || pendingVariant == currentVariant) {
          return const Success<void>(null);
        }
        currentVariant = pendingVariant;
      }
    } finally {
      _isSwitching = false;
      _pendingVariant = null;
    }
  }
}
