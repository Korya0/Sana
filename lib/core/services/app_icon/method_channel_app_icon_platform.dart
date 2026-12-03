import 'package:flutter/services.dart';
import 'package:sana/core/services/app_icon/app_icon_constants.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';

class MethodChannelAppIconPlatform implements AppIconPlatform {
  MethodChannelAppIconPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(AppIconConstants.channelName);

  final MethodChannel _channel;

  @override
  bool get isSupported => AppIconPlatformSupport.isSupported;

  // Sends the variant to the native alias switch.
  @override
  Future<void> setVariant(AppIconVariant variant) => _channel
      .invokeMethod<void>(AppIconConstants.methodSetVariant, switch (variant) {
        AppIconVariant.light => AppIconConstants.variantLight,
        AppIconVariant.dark => AppIconConstants.variantDark,
      });
}
