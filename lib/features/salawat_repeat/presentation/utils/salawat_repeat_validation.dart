import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';

abstract final class SalawatRepeatValidation {
  // Last minute of the day
  static const int _minuteOfDayMax = Duration.minutesPerDay - 1;

  // True when every setting on the screen may be saved as it stands
  static bool isValid(SalawatRepeatSettingsEntity settings) =>
      _isIntervalValid(settings.intervalMinutes) &&
      _isWindowValid(
        settings.window,
        settings.customStartMinute,
        settings.customEndMinute,
      );

  // Interval in allowed range
  static bool _isIntervalValid(int minutes) =>
      minutes >= SalawatRepeatConstants.intervalMinMinutes &&
      minutes <= SalawatRepeatConstants.intervalMaxMinutes &&
      minutes % SalawatRepeatConstants.intervalStepMinutes == 0;

  // A custom window needs two different ends inside the day
  static bool _isWindowValid(
    SalawatRepeatWindow window,
    int customStartMinute,
    int customEndMinute,
  ) {
    if (window != SalawatRepeatWindow.custom) return true;
    if (customStartMinute < 0 || customStartMinute > _minuteOfDayMax) {
      return false;
    }
    if (customEndMinute < 0 || customEndMinute > _minuteOfDayMax) return false;
    return customStartMinute != customEndMinute;
  }
}
