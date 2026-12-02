import 'package:flutter/material.dart';

class AppColorsCommon {
  AppColorsCommon._();

  // Invisible fills and gradients
  static const Color transparent = Color(0x00000000);

  // Fixed black foreground
  static const Color black = Color(0xFF000000);

  // Fixed white foreground
  static const Color white = Color(0xFFFFFFFF);

  // Success feedback surfaces
  static const Color successColor = Color(0xFF2E7D32);

  // Warning feedback surfaces
  static const Color warningColor = Color(0xFFED9D21);

  // Error feedback surfaces
  static const Color errorColor = Color(0xFFD32F2F);

  // Info feedback surfaces
  static const Color infoColor = Color(0xFF1976D2);

  // Maktaba cover backgrounds — one fixed color per library category, painted
  // on the drawn book covers; identical in light and dark because a cover does
  // not change with the theme. Every value keeps white text readable.
  static const Map<String, Color> maktabaCoverColors = <String, Color>{
    'tafsir': Color(0xFF2F6E52), // تفسير — أخضر عميق
    'hadith': Color(0xFF257057), // حديث — أخضر مائل للزيتي
    'fiqh': Color(0xFF5F4B9E), // فقه — بنفسجي
    'aqeedah': Color(0xFF6E5A38), // اعتقاد — بني زيتوني
    'seerah': Color(0xFF2E7D5C), // سيرة — أخضر مخضر
    'tarajim': Color(0xFF7A55A6), // تراجم — بنفسجي فاتح
    'history': Color(0xFF2C7A8C), // تاريخ — تركوازي
    'language': Color(0xFF6E5238), // لغة — بني دافئ
    'adab': Color(0xFF5E6B3B), // أدب — زيتوني
    'akhlaq': Color(0xFF7C5A46), // أخلاق — بني فاتح
    'turath': Color(0xFF3D6A8F), // تراث — أزرق فولاذي
  };
}
