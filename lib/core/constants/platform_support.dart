import 'package:flutter/foundation.dart';

abstract final class PlatformSupport {
  PlatformSupport._();

  // Native Android bridges only run on Android.
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
}
