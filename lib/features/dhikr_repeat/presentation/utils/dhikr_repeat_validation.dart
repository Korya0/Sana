import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

abstract final class DhikrRepeatValidation {
  // Last minute of the day
  static const int _minuteOfDayMax = Duration.minutesPerDay - 1;

  // True when every setting on the screen may be saved as it stands
  static bool isValid(DhikrRepeatSettingsEntity settings) =>
      _isIntervalValid(settings.intervalMinutes) &&
      _isWindowValid(
        settings.window,
        settings.customStartMinute,
        settings.customEndMinute,
      );

  // Interval in allowed range
  static bool _isIntervalValid(int minutes) =>
      minutes >= DhikrRepeatConstants.intervalMinMinutes &&
      minutes <= DhikrRepeatConstants.intervalMaxMinutes &&
      minutes % DhikrRepeatConstants.intervalStepMinutes == 0;

  // A custom window needs two different ends inside the day
  static bool _isWindowValid(
    DhikrRepeatWindow window,
    int customStartMinute,
    int customEndMinute,
  ) {
    if (window != DhikrRepeatWindow.custom) return true;
    if (customStartMinute < 0 || customStartMinute > _minuteOfDayMax) {
      return false;
    }
    if (customEndMinute < 0 || customEndMinute > _minuteOfDayMax) return false;
    return customStartMinute != customEndMinute;
  }
}
