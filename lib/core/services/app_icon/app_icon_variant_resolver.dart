import 'package:flutter/material.dart';
import 'package:sana/core/services/app_icon/app_icon_platform.dart';

abstract final class AppIconVariantResolver {
  AppIconVariantResolver._();

  // System follows the device theme at the moment the app leaves the screen.
  static AppIconVariant resolve({
    required ThemeMode mode,
    required Brightness deviceBrightness,
  }) => switch (mode) {
    ThemeMode.light => AppIconVariant.light,
    ThemeMode.dark => AppIconVariant.dark,
    ThemeMode.system =>
      deviceBrightness == Brightness.dark
          ? AppIconVariant.dark
          : AppIconVariant.light,
  };
}
