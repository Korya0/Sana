import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';

/// The window and interval rules for the repeating reminder.
///
/// The native chain owns firing; this mirrors the same rule so the screen can
/// show the next time and so the rule stays covered by tests.
abstract final class SalawatRepeatSchedule {
  /// Next firing after [now], or null when the reminder is off.
  static DateTime? nextFire(
    SalawatRepeatSettingsEntity settings,
    DateTime now,
  ) {
    if (!settings.isEnabled) return null;
    final candidate = now.add(Duration(minutes: settings.intervalMinutes));
    if (settings.isAllDay) return candidate;
    if (isInsideWindow(candidate, settings)) return candidate;
    return nextWindowStart(candidate, settings.windowStartMinute);
  }

  /// Whether [moment] sits inside the active window, midnight crossing included.
  static bool isInsideWindow(
    DateTime moment,
    SalawatRepeatSettingsEntity settings,
  ) {
    if (settings.isAllDay) return true;
    final minute = moment.hour * Duration.minutesPerHour + moment.minute;
    final start = settings.windowStartMinute;
    final end = settings.windowEndMinute;
    if (start < end) return minute >= start && minute < end;
    return minute >= start || minute < end;
  }

  /// First window opening at or after [from].
  static DateTime nextWindowStart(DateTime from, int startMinute) {
    final hour = startMinute ~/ Duration.minutesPerHour;
    final minute = startMinute % Duration.minutesPerHour;
    final today = DateTime(from.year, from.month, from.day, hour, minute);
    if (today.isAfter(from)) return today;
    return DateTime(from.year, from.month, from.day + 1, hour, minute);
  }
}
