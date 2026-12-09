import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';

/// What the screen must satisfy before it may be saved.
///
/// The sound and the reminder switch cannot be wrong: the sound is one of the
/// three bundled files and the switch is a bool, so both always pass. What can
/// be wrong is the interval (the spec allows 15 to 120 minutes in steps of 5)
/// and a custom window whose two ends are the same minute, which would leave
/// the window with no length at all.
class DhikrRepeatValidation {
  const DhikrRepeatValidation._();

  // Minutes in a day, the range a custom end may take
  static const int _minuteOfDayMax = 1439;

  // True when every setting on the screen may be saved as it stands
  static bool isValid(DhikrRepeatSettingsEntity settings) =>
      _isIntervalValid(settings.intervalMinutes) &&
      _isWindowValid(
        settings.window,
        settings.customStartMinute,
        settings.customEndMinute,
      );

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
