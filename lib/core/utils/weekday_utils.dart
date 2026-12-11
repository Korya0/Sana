import 'package:sana/core/constants/app_strings.dart';

abstract final class WeekdayUtils {
  // Localized label for a DateTime weekday (1-7); null for any value
  // outside that range, so a caller bug surfaces instead of being
  // silently relabelled as Monday.
  static String? label(int weekday) => switch (weekday) {
    DateTime.monday => AppStrings.dayMonday,
    DateTime.tuesday => AppStrings.dayTuesday,
    DateTime.wednesday => AppStrings.dayWednesday,
    DateTime.thursday => AppStrings.dayThursday,
    DateTime.friday => AppStrings.dayFriday,
    DateTime.saturday => AppStrings.daySaturday,
    DateTime.sunday => AppStrings.daySunday,
    _ => null,
  };
}
