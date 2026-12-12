import 'package:flutter/services.dart';
import 'package:sana/core/constants/platform_support.dart';
import 'package:sana/core/services/app_icon/app_icon_constants.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';
import 'package:sana/core/services/app_icon/app_icon_service.dart';

class MethodChannelAppIconPlatform implements AppIconPlatform {
  MethodChannelAppIconPlatform({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel(AppIconServiceConstants.channelName);

  final MethodChannel _channel;

  // Launcher aliases are switched by the native Android bridge only.
  @override
  bool get isSupported => PlatformSupport.isAndroid;

  // Sends the variant to the native alias switch.
  @override
  Future<void> setVariant(AppIconVariant variant) =>
      _channel.invokeMethod<void>(
        AppIconServiceConstants.methodSetVariant,
        variant.name,
      );
}
