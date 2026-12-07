import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_assets.dart';

class AppImages {
  const AppImages._(this._isDark);

  final bool _isDark;

  String get logo => _isDark ? AppAssets.logoDark : AppAssets.logoLight;
}

extension AssetsExtension on BuildContext {
  // Theme-aware image paths.
  AppImages get image =>
      AppImages._(Theme.of(this).brightness == Brightness.dark);
}
