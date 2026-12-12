import 'package:flutter/material.dart';
import 'package:sana/core/theme/colors/colors_dark.dart';
import 'package:sana/core/theme/colors/colors_light.dart';

class AppColorsCommon {
  AppColorsCommon._();

  // Resolved notification accent for the given device brightness (D-009)
  static Color notificationAccent(Brightness brightness) =>
      brightness == Brightness.dark
      ? AppColorsDark.primary
      : AppColorsLight.primary;

  // Invisible fills and gradients
  static const Color transparent = Color(0x00000000);

  // Fixed black foreground
  static const Color black = Color(0xFF000000);

  // Fixed white foreground
  static const Color white = Color(0xFFFFFFFF);

  // Success feedback surfaces
  static const Color successColor = Color(0xFF2E7D32);

  // Error feedback surfaces
  static const Color errorColor = Color(0xFFD32F2F);

  // Info feedback surfaces
  static const Color infoColor = Color(0xFF1976D2);

  // Category tint of the drawn Maktaba covers; one color per library category.
  static const Map<String, Color> maktabaCoverColors = <String, Color>{
    'tafsir': Color(0xFF2F6E52),
    'hadith': Color(0xFF257057),
    'fiqh': Color(0xFF5F4B9E),
    'aqeedah': Color(0xFF6E5A38),
    'seerah': Color(0xFF2E7D5C),
    'tarajim': Color(0xFF7A55A6),
    'history': Color(0xFF2C7A8C),
    'language': Color(0xFF6E5238),
    'adab': Color(0xFF5E6B3B),
    'akhlaq': Color(0xFF7C5A46),
    'turath': Color(0xFF3D6A8F),
  };
}
