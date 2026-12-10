import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

class DhikrRepeatSettingsEntity {
  const DhikrRepeatSettingsEntity({
    this.isEnabled = false,
    this.sound = DhikrRepeatSound.defaultSound,
    this.intervalMinutes = 30,
    this.window = DhikrRepeatWindow.allDay,
    this.customStartMinute = 600,
    this.customEndMinute = 1320,
  });

  final bool isEnabled;
  final DhikrRepeatSound sound;
  final int intervalMinutes;
  final DhikrRepeatWindow window;
  final int customStartMinute;
  final int customEndMinute;

  // First minute of the active window, 0 for a window around the clock
  int get windowStartMinute => switch (window) {
    DhikrRepeatWindow.allDay => 0,
    DhikrRepeatWindow.tenToTen => 600,
    DhikrRepeatWindow.custom => customStartMinute,
  };

  // Last minute of the active window, 0 for a window around the clock
  int get windowEndMinute => switch (window) {
    DhikrRepeatWindow.allDay => 0,
    DhikrRepeatWindow.tenToTen => 1320,
    DhikrRepeatWindow.custom => customEndMinute,
  };

  // True when the chain fires around the clock
  bool get isAllDay =>
      window == DhikrRepeatWindow.allDay ||
      windowStartMinute == windowEndMinute;

  // Copies entity
  DhikrRepeatSettingsEntity copyWith({
    bool? isEnabled,
    DhikrRepeatSound? sound,
    int? intervalMinutes,
    DhikrRepeatWindow? window,
    int? customStartMinute,
    int? customEndMinute,
  }) => DhikrRepeatSettingsEntity(
    isEnabled: isEnabled ?? this.isEnabled,
    sound: sound ?? this.sound,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    window: window ?? this.window,
    customStartMinute: customStartMinute ?? this.customStartMinute,
    customEndMinute: customEndMinute ?? this.customEndMinute,
  );

  @override
  bool operator ==(Object other) =>
      other is DhikrRepeatSettingsEntity &&
      other.isEnabled == isEnabled &&
      other.sound == sound &&
      other.intervalMinutes == intervalMinutes &&
      other.window == window &&
      other.customStartMinute == customStartMinute &&
      other.customEndMinute == customEndMinute;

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
