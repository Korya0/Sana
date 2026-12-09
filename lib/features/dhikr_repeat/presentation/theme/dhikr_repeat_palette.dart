import 'package:flutter/material.dart';

/// The brand gold of this feature's approved board.
///
/// The app's light theme is green, and the board for this screen is gold in
/// both themes. The values live here so no widget carries a raw color.
abstract final class DhikrRepeatPalette {
  DhikrRepeatPalette._();

  // Selected surfaces and the primary accent
  static const Color gold = Color(0xFFD4AF37);

  // Hairline around a selected surface
  static const Color goldBorder = Color(0xFFE6C85A);

  // Text and icons drawn on gold
  static const Color onGold = Color(0xFF000000);

  // Gold text on a light card, deepened until it reads at 4.5:1
  static const Color goldText = Color(0xFF7A5F12);
}
