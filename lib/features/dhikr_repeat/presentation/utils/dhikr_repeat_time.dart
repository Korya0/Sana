import 'package:flutter/material.dart';

/// Clock labels for the repeat settings.
///
/// Times are shown the same way the rest of the app shows a time, through the
/// app's Arabic material localizations.
abstract final class DhikrRepeatTime {
  DhikrRepeatTime._();

  // Time of day for a minute of the day
  static TimeOfDay toTimeOfDay(int minuteOfDay) => TimeOfDay(
    hour: (minuteOfDay ~/ Duration.minutesPerHour) % Duration.hoursPerDay,
    minute: minuteOfDay % Duration.minutesPerHour,
  );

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
