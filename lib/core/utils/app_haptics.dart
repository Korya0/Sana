import 'package:flutter/services.dart';
import 'package:sana/core/constants/app_durations.dart';

abstract final class AppHaptics {
  static Future<void> lightImpact() => HapticFeedback.vibrate();

  static Future<void> doubleTapImpact() async {
    await HapticFeedback.vibrate();
    await Future<void>.delayed(AppDurations.ms200);
    await HapticFeedback.vibrate();
  }
}
