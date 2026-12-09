import 'package:flutter/material.dart';

/// The brand gold of this feature's approved board.
///
/// The app's light theme is green, and the board for this screen is gold in
/// both themes. The values live here so no widget carries a raw color.
abstract final class DhikrRepeatPalette {
  DhikrRepeatPalette._();

  // Selected surfaces and the primary accent
  static const Color gold = Color(0xFFD4AF37);

  // Rings, accent bars, hairlines and icons on a light card: the board's
  // gold at 2.10:1 is too faint for a UI component, so it is deepened until
  // it reads at 3:1 against the light card and the light scaffold
  static const Color goldUi = Color(0xFF9C7C1E);

  // Text and icons drawn on gold
  static const Color onGold = Color(0xFF000000);

  // Gold text on a light card, deepened until it reads at 4.5:1
  static const Color goldText = Color(0xFF7A5F12);
}
