import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';

/// The reminder settings as saved and edited.
class SalawatRepeatSettingsEntity {
  // Creates entity
  const SalawatRepeatSettingsEntity({
    this.isEnabled = false,
    this.sound = SalawatRepeatSound.defaultSound,
    this.intervalMinutes = defaultIntervalMinutes,
    this.window = SalawatRepeatWindow.allDay,
    this.customStartMinute = customDefaultStartMinute,
    this.customEndMinute = customDefaultEndMinute,
  });

  // Default interval, in minutes
  static const int defaultIntervalMinutes = 30;

  // The 10:00 to 22:00 window bounds
  static const int tenToTenStartMinute = 600;
  static const int tenToTenEndMinute = 1320;

  // Default custom window bounds, 08:00 to 23:00
  static const int customDefaultStartMinute = 8 * Duration.minutesPerHour;
  static const int customDefaultEndMinute = 23 * Duration.minutesPerHour;

  // Interval bounds, in minutes
  static const int intervalMinMinutes = 15;
  static const int intervalMaxMinutes = 120;
  static const int intervalStepMinutes = 5;

  final bool isEnabled;
  final SalawatRepeatSound sound;
  final int intervalMinutes;
  final SalawatRepeatWindow window;
  final int customStartMinute;
  final int customEndMinute;

  // First minute of the active window, 0 for a window around the clock
  int get windowStartMinute => switch (window) {
    SalawatRepeatWindow.allDay => 0,
    SalawatRepeatWindow.tenToTen => tenToTenStartMinute,
    SalawatRepeatWindow.custom => customStartMinute,
  };

  // Last minute of the active window, 0 for a window around the clock
  int get windowEndMinute => switch (window) {
    SalawatRepeatWindow.allDay => 0,
    SalawatRepeatWindow.tenToTen => tenToTenEndMinute,
    SalawatRepeatWindow.custom => customEndMinute,
  };

  // True when the chain fires around the clock
  bool get isAllDay =>
      window == SalawatRepeatWindow.allDay ||
      windowStartMinute == windowEndMinute;

  // Copies entity
  SalawatRepeatSettingsEntity copyWith({
    bool? isEnabled,
    SalawatRepeatSound? sound,
    int? intervalMinutes,
    SalawatRepeatWindow? window,
    int? customStartMinute,
    int? customEndMinute,
  }) => SalawatRepeatSettingsEntity(
    isEnabled: isEnabled ?? this.isEnabled,
    sound: sound ?? this.sound,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    window: window ?? this.window,
    customStartMinute: customStartMinute ?? this.customStartMinute,
    customEndMinute: customEndMinute ?? this.customEndMinute,
  );

  // Compares entity
  @override
  bool operator ==(Object other) =>
      other is SalawatRepeatSettingsEntity &&
      other.isEnabled == isEnabled &&
      other.sound == sound &&
      other.intervalMinutes == intervalMinutes &&
      other.window == window &&
      other.customStartMinute == customStartMinute &&
      other.customEndMinute == customEndMinute;

  // Hashes entity
  @override
  int get hashCode => Object.hash(
    isEnabled,
    sound,
    intervalMinutes,
    window,
    customStartMinute,
    customEndMinute,
  );
}
