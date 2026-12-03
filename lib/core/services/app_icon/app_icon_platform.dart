import 'package:flutter/foundation.dart';

enum AppIconVariant { light, dark }

abstract class AppIconPlatform {
  bool get isSupported;

  Future<void> setVariant(AppIconVariant variant);
}

abstract final class AppIconPlatformSupport {
  AppIconPlatformSupport._();

  // Launcher aliases are switched by the native Android bridge only.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
}
