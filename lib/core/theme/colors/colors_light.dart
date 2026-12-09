import 'package:flutter/material.dart';

class AppColorsLight {
  AppColorsLight._();

  // Screen background
  static const Color scaffoldBackgroundColor = Color(0xFFF5F6F8);
  // Cards and default surfaces
  static const Color secondaryScaffoldBackgroundColor = Color(0xFFFFFFFF);

  // Primary brand
  static const Color primary = Color(0xFF2E7D32);
  // Secondary brand
  static const Color secondary = Color(0xFF246B3B);

  // Main readable text
  static const Color textPrimary = Color(0xFF000000);
  // Supporting text — 4.60:1 on screen, 4.97:1 on cards
  static const Color textSecondary = Color(0xFF667085);
  // Disabled text
  static const Color textDisabled = Color(0xFFBBBEC3);
  // Error text on cards
  static const Color errorText = Color(0xFFD32F2F);

  // Default icons in chrome; matches main text (app bars, sheets, options)
  static const Color iconNeutral = Color(0xFF000000);
  // Brand-forward icons
  static const Color iconPrimary = Color(0xFF2E7D32);
  // Supporting icons
  static const Color iconSecondary = Color(0xFF667085);
  // Disabled icons
  static const Color iconDisabled = Color(0xFFBBBEC3);

  // Brand-colored text
  static const Color textBrand = Color(0xFF2E7D32);
  // Secondary brand text
  static const Color textBrandSecondary = Color(0xFF246B3B);

  // Brand-colored icons
  static const Color iconBrand = Color(0xFF2E7D32);
  // Secondary brand icons
  static const Color iconBrandSecondary = Color(0xFF246B3B);

  // Brand backgrounds
  static const Color surfaceBrand = Color(0xFF2E7D32);
  // Secondary brand backgrounds
  static const Color surfaceBrandSecondary = Color(0xFF246B3B);

  // Selected backgrounds
  static const Color surfaceSelected = Color(0xFFEAF6EC);
  // A chosen row's muted brand fill: the render's #3E8742 darkened by two
  // steps per channel, which is what lifts the white label from 4.42:1 to
  // 4.65:1 without a visible change
  static const Color surfaceBrandMuted = Color(0xFF3C8341);
  // Disabled backgrounds
  static const Color surfaceDisabled = Color(0xFFF0F1F3);

  // Brand border
  static const Color borderBrand = Color(0xFF2E7D32);
  // Neutral divider
  static const Color dividerColor = Color(0xFFE5E7EB);
  // Empty progress track
  static const Color trackColor = dividerColor;

  // Primary action background
  static const Color actionPrimary = Color(0xFF2E7D32);
  // Secondary action background
  static const Color actionSecondary = Color(0xFF246B3B);

  // Text on primary actions
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  // Icons on primary actions
  static const Color iconOnPrimary = Color(0xFFFFFFFF);
  // Text on secondary actions
  static const Color textOnSecondary = Color(0xFFFFFFFF);
}
