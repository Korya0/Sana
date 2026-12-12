import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/theme/colors/app_colors_common.dart';
import 'package:sana/core/theme/icons/app_icons.dart';

// Display title of a category key
String maktabaCategoryTitle(String key) => switch (key) {
  'tafsir' => AppStrings.quranTafsir,
  'hadith' => AppStrings.maktabaCategoryHadith,
  'fiqh' => AppStrings.maktabaCategoryFiqh,
  'aqeedah' => AppStrings.maktabaCategoryAqeedah,
  'seerah' => AppStrings.maktabaCategorySeerah,
  'tarajim' => AppStrings.maktabaCategoryTarajim,
  'history' => AppStrings.maktabaCategoryHistory,
  'language' => AppStrings.maktabaCategoryLanguage,
  'adab' => AppStrings.maktabaCategoryAdab,
  'akhlaq' => AppStrings.maktabaCategoryAkhlaq,
  'turath' => AppStrings.maktabaCategoryTurath,
  _ => key,
};

// Icon of a category key
IconData maktabaCategoryIcon(String key) => switch (key) {
  'tafsir' => AppIcons.maktabaTafsir,
  'hadith' => AppIcons.maktabaHadith,
  'fiqh' => AppIcons.maktabaFiqh,
  'aqeedah' => AppIcons.maktabaAqeedah,
  'seerah' => AppIcons.maktabaSeerah,
  'tarajim' => AppIcons.maktabaTarajim,
  'history' => AppIcons.maktabaHistory,
  'language' => AppIcons.maktabaLanguage,
  'adab' => AppIcons.maktabaAdab,
  'akhlaq' => AppIcons.maktabaAkhlaq,
  'turath' => AppIcons.maktabaTurath,
  _ => AppIcons.maktaba,
};

// Leather the drawn covers are bound in; the category color tints it lightly
// so the shelf keeps one printed-cover look while still hinting at a category.
const Color maktabaCoverLeather = Color(0xFF4A3527);

// Cover background color of a category key; unknown keys fall back to the
// turath color so a cover is never transparent.
Color maktabaCoverColor(String key) => Color.lerp(
  maktabaCoverLeather,
  AppColorsCommon.maktabaCoverColors[key] ??
      AppColorsCommon.maktabaCoverColors['turath']!,
  0.22,
)!;
