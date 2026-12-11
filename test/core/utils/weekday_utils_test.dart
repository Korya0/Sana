import 'package:flutter_test/flutter_test.dart';
import 'package:sana/core/constants/app_strings.dart';
import 'package:sana/core/utils/weekday_utils.dart';

void main() {
  group('WeekdayUtils', () {
    test('labels DateTime weekdays 1-7', () {
      expect(WeekdayUtils.label(DateTime.monday), AppStrings.dayMonday);
      expect(WeekdayUtils.label(DateTime.tuesday), AppStrings.dayTuesday);
      expect(WeekdayUtils.label(DateTime.wednesday), AppStrings.dayWednesday);
      expect(WeekdayUtils.label(DateTime.thursday), AppStrings.dayThursday);
      expect(WeekdayUtils.label(DateTime.friday), AppStrings.dayFriday);
      expect(WeekdayUtils.label(DateTime.saturday), AppStrings.daySaturday);
      expect(WeekdayUtils.label(DateTime.sunday), AppStrings.daySunday);
    });

    test('asserts outside 1-7 in debug', () {
      expect(() => WeekdayUtils.label(0), throwsAssertionError);
      expect(() => WeekdayUtils.label(8), throwsAssertionError);
    });
  });
}
