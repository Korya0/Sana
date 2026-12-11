import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/error/failure.dart';
import 'package:sana/core/error/result.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';
import 'package:sana/core/utils/app_logger.dart';

abstract final class AppIconConstants {
  AppIconConstants._();

  static const String channelName = 'sana/app_icon';
  static const String methodSetVariant = 'setVariant';
}

abstract class AppIconPlatform {
  bool get isSupported;

  Future<void> setVariant(AppIconVariant variant);
}

class MethodChannelAppIconPlatform implements AppIconPlatform {
  MethodChannelAppIconPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(AppIconConstants.channelName);

  final MethodChannel _channel;

  // Launcher aliases are switched by the native Android bridge only.
  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // Sends the variant to the native alias switch.
  @override
  Future<void> setVariant(AppIconVariant variant) =>
      _channel.invokeMethod<void>(
        AppIconConstants.methodSetVariant,
        variant.name,
      );
}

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
            : const UnknownFailure(message: AppStrings.appIconSwitchError),
      );
    } finally {
      _isSwitching = false;
    }
  }
}
