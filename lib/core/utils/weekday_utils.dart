import 'package:sana/core/constants/app_strings.dart';

class WeekdayUtils {
  WeekdayUtils._();

  // Localized label for a DateTime weekday (1-7)
  static String label(int weekday) => switch (weekday) {
    1 => AppStrings.dayMonday,
    2 => AppStrings.dayTuesday,
    3 => AppStrings.dayWednesday,
    4 => AppStrings.dayThursday,
    5 => AppStrings.dayFriday,
    6 => AppStrings.daySaturday,
    7 => AppStrings.daySunday,
    _ => AppStrings.dayMonday,
  };
}
