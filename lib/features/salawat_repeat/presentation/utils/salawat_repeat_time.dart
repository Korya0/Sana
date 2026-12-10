import 'package:flutter/material.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';

/// Clock labels for the repeat settings.
///
/// Times are shown the same way the rest of the app shows a time, through the
/// app's Arabic material localizations.
abstract final class SalawatRepeatTime {
  // Window phrase for a minute formatter
  static String windowLabel(
    SalawatRepeatSettingsEntity settings,
    String Function(int minuteOfDay) formatMinute,
  ) => switch (settings.window) {
    SalawatRepeatWindow.allDay => AppStrings.salawatRepeatWindowAllDay,
    SalawatRepeatWindow.tenToTen => AppStrings.salawatRepeatWindowTenToTen,
    SalawatRepeatWindow.custom => AppStrings.salawatRepeatCustomSummary(
      formatMinute(settings.customStartMinute),
      formatMinute(settings.customEndMinute),
    ),
  };

  // Time of day for a minute of the day
  static TimeOfDay toTimeOfDay(int minuteOfDay) => TimeOfDay(
    hour: (minuteOfDay ~/ Duration.minutesPerHour) % Duration.hoursPerDay,
    minute: minuteOfDay % Duration.minutesPerHour,
  );

  // Minute of day for a time
  static int fromTimeOfDay(TimeOfDay time) =>
      time.hour * Duration.minutesPerHour + time.minute;

  // Localized clock label for a minute of the day
  static String label(BuildContext context, int minuteOfDay) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        toTimeOfDay(minuteOfDay),
        alwaysUse24HourFormat: false,
      );

  // Localized clock label for a moment
  static String labelForMoment(BuildContext context, DateTime moment) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(moment),
        alwaysUse24HourFormat: false,
      );

  // Plain 24 hour label for a minute of the day, used in notification text
  static String plain(int minuteOfDay) {
    final hour =
        (minuteOfDay ~/ Duration.minutesPerHour) % Duration.hoursPerDay;
    final minute = minuteOfDay % Duration.minutesPerHour;
    return '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }
}
