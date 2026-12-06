import 'package:flutter/services.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_constants.dart';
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

  @override
  bool get isSupported => _platform.isSupported;

  // Switches the enabled launcher alias; one switch runs at a time.
  @override
  Future<Result<void>> apply(AppIconVariant variant) async {
    if (!isSupported || _isSwitching) return const Success<void>(null);

    _isSwitching = true;
    try {
      await _platform.setVariant(variant);
      return const Success<void>(null);
    } on MissingPluginException {
      // Expected on a build without the native bridge.
      return const Success<void>(null);
    } on PlatformException catch (error, stackTrace) {
      _logger.error(
        AppIconConstants.switchFailureMessage,
        error: error,
        stackTrace: stackTrace,
      );
      return const FailureResult<void>(
        GeneralFailure(message: AppIconConstants.switchFailureMessage),
      );
    } finally {
      _isSwitching = false;
    }
  }
}
