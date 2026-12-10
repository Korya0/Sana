import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/salawat_repeat/data/constants/salawat_repeat_constants.dart';
import 'package:sana/features/salawat_repeat/domain/entities/salawat_repeat_settings_entity.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_sound.dart';
import 'package:sana/features/salawat_repeat/domain/enums/salawat_repeat_window.dart';
import 'package:sana/features/salawat_repeat/domain/extensions/salawat_repeat_schedule.dart';

void main() {
  group('SalawatRepeatConstants.clampInterval', () {
    test('keeps the bounds and the step grid', () {
      expect(SalawatRepeatConstants.clampInterval(10), 15);
      expect(SalawatRepeatConstants.clampInterval(15), 15);
      expect(SalawatRepeatConstants.clampInterval(30), 30);
      expect(SalawatRepeatConstants.clampInterval(32), 30);
      expect(SalawatRepeatConstants.clampInterval(33), 35);
      expect(SalawatRepeatConstants.clampInterval(120), 120);
      expect(SalawatRepeatConstants.clampInterval(500), 120);
    });
  });

  group('SalawatRepeatSound', () {
    test('resolves keys and numbers', () {
      expect(SalawatRepeatSound.values.length, 4);
      expect(
        SalawatRepeatSound.fromKey('salawat_nabi_2'),
        SalawatRepeatSound.salawatNabi2,
      );
      expect(SalawatRepeatSound.fromKey('missing'), isNull);
      expect(SalawatRepeatSound.salawatNabi1.number, 1);
      expect(SalawatRepeatSound.salawatNabi3.durationSeconds, 2.8);
    });

    test('builds a versioned channel id per sound', () {
      expect(
        SalawatRepeatConstants.channelIdFor(
          SalawatRepeatSound.salawatNabi1.key,
        ),
        'salawat_repeat_salawat_nabi_1_v1',
      );
    });
  });

  group('SalawatRepeatSettingsEntity', () {
    test('maps each window to its minutes', () {
      const allDay = SalawatRepeatSettingsEntity();
      expect(allDay.windowStartMinute, 0);
      expect(allDay.windowEndMinute, 0);
      expect(allDay.isAllDay, isTrue);

      const tenToTen = SalawatRepeatSettingsEntity(
        window: SalawatRepeatWindow.tenToTen,
      );
      expect(tenToTen.windowStartMinute, 600);
      expect(tenToTen.windowEndMinute, 1320);
      expect(tenToTen.isAllDay, isFalse);

      const custom = SalawatRepeatSettingsEntity(
        window: SalawatRepeatWindow.custom,
        customStartMinute: 1320,
        customEndMinute: 360,
      );
      expect(custom.windowStartMinute, 1320);
      expect(custom.windowEndMinute, 360);
      expect(custom.isAllDay, isFalse);
    });

    test('treats a custom window with equal ends as all day', () {
      const settings = SalawatRepeatSettingsEntity(
        window: SalawatRepeatWindow.custom,
        customStartMinute: 600,
        customEndMinute: 600,
      );
      expect(settings.isAllDay, isTrue);
    });

    test('copies and compares by value', () {
      const settings = SalawatRepeatSettingsEntity();
      final changed = settings.copyWith(isEnabled: true, intervalMinutes: 45);
      expect(changed.isEnabled, isTrue);
      expect(changed.intervalMinutes, 45);
      expect(changed.sound, settings.sound);
      expect(changed, isNot(settings));
      expect(changed, settings.copyWith(isEnabled: true, intervalMinutes: 45));
      expect(
        changed.hashCode,
        settings.copyWith(isEnabled: true, intervalMinutes: 45).hashCode,
      );
    });
  });

  group('SalawatRepeatSchedule', () {
    final now = DateTime(2026, 3, 10, 12);

    test('returns null while the reminder is off', () {
      expect(
        SalawatRepeatSchedule.nextFire(
          const SalawatRepeatSettingsEntity(),
          now,
        ),
        isNull,
      );
    });

    test('adds the interval around the clock', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        intervalMinutes: 30,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, now),
        DateTime(2026, 3, 10, 12, 30),
      );
    });

    test('the first reminder comes one interval after saving', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 11)),
        DateTime(2026, 3, 10, 11, 30),
      );
    });

    test('a save before the window waits for the window start', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      // Saved at 07:00 and the window opens at 10:00: the first reminder is
      // 10:00, not 10:30
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 7)),
        DateTime(2026, 3, 10, 10),
      );
    });

    test('a save whose interval ends past the window waits for the start', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.tenToTen,
        intervalMinutes: 60,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 21, 30)),
        DateTime(2026, 3, 11, 10),
      );
    });

    test('keeps the interval inside the window', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 15)),
        DateTime(2026, 3, 10, 15, 30),
      );
    });

    test('jumps to the next window start from outside', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 22, 45)),
        DateTime(2026, 3, 11, 10),
      );
    });

    test('handles a custom window that crosses midnight', () {
      const settings = SalawatRepeatSettingsEntity(
        isEnabled: true,
        window: SalawatRepeatWindow.custom,
        customStartMinute: 1320,
        customEndMinute: 360,
        intervalMinutes: 60,
      );
      expect(
        SalawatRepeatSchedule.isInsideWindow(
          DateTime(2026, 3, 10, 23),
          settings,
        ),
        isTrue,
      );
      expect(
        SalawatRepeatSchedule.isInsideWindow(
          DateTime(2026, 3, 11, 5, 59),
          settings,
        ),
        isTrue,
      );
      expect(
        SalawatRepeatSchedule.isInsideWindow(
          DateTime(2026, 3, 11, 12),
          settings,
        ),
        isFalse,
      );
      expect(
        SalawatRepeatSchedule.nextFire(settings, DateTime(2026, 3, 11, 12)),
        DateTime(2026, 3, 11, 22),
      );
    });

    test('finds the next window start on the same or the next day', () {
      expect(
        SalawatRepeatSchedule.nextWindowStart(DateTime(2026, 3, 10, 9), 600),
        DateTime(2026, 3, 10, 10),
      );
      expect(
        SalawatRepeatSchedule.nextWindowStart(DateTime(2026, 3, 10, 10), 600),
        DateTime(2026, 3, 11, 10),
      );
    });
  });
}
