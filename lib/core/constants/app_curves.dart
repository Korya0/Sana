import 'package:flutter/animation.dart';

class AppCurves {
  AppCurves._();

  // Shared fade/press curve for controls and field feedback.
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeOutBack = Curves.easeOutBack;
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeInCubic = Curves.easeInCubic;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve easeInOutCubic = Curves.easeInOutCubic;
}
