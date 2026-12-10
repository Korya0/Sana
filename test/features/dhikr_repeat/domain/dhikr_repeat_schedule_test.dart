import 'package:flutter_test/flutter_test.dart';
import 'package:sana/features/dhikr_repeat/data/constants/dhikr_repeat_constants.dart';
import 'package:sana/features/dhikr_repeat/domain/entities/dhikr_repeat_settings_entity.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_sound.dart';
import 'package:sana/features/dhikr_repeat/domain/enums/dhikr_repeat_window.dart';
import 'package:sana/features/dhikr_repeat/domain/extensions/dhikr_repeat_schedule.dart';

void main() {
  group('DhikrRepeatConstants.clampInterval', () {
    test('keeps the bounds and the step grid', () {
      expect(DhikrRepeatConstants.clampInterval(10), 15);
      expect(DhikrRepeatConstants.clampInterval(15), 15);
      expect(DhikrRepeatConstants.clampInterval(30), 30);
      expect(DhikrRepeatConstants.clampInterval(32), 30);
      expect(DhikrRepeatConstants.clampInterval(33), 35);
      expect(DhikrRepeatConstants.clampInterval(120), 120);
      expect(DhikrRepeatConstants.clampInterval(500), 120);
    });
  });

  group('DhikrRepeatSound', () {
    test('resolves keys and numbers', () {
      expect(DhikrRepeatSound.values.length, 4);
      expect(
        DhikrRepeatSound.fromKey('salawat_nabi_2'),
        DhikrRepeatSound.salawatNabi2,
      );
      expect(DhikrRepeatSound.fromKey('missing'), isNull);
      expect(DhikrRepeatSound.salawatNabi1.number, 1);
      expect(DhikrRepeatSound.salawatNabi3.durationSeconds, 2.8);
    });

    test('builds a versioned channel id per sound', () {
      expect(
        DhikrRepeatConstants.channelIdFor(DhikrRepeatSound.salawatNabi1.key),
        'dhikr_repeat_salawat_nabi_1_v1',
      );
    });
  });

  group('DhikrRepeatSettingsEntity', () {
    test('maps each window to its minutes', () {
      const allDay = DhikrRepeatSettingsEntity();
      expect(allDay.windowStartMinute, 0);
      expect(allDay.windowEndMinute, 0);
      expect(allDay.isAllDay, isTrue);

      const tenToTen = DhikrRepeatSettingsEntity(
        window: DhikrRepeatWindow.tenToTen,
      );
      expect(tenToTen.windowStartMinute, 600);
      expect(tenToTen.windowEndMinute, 1320);
      expect(tenToTen.isAllDay, isFalse);

      const custom = DhikrRepeatSettingsEntity(
        window: DhikrRepeatWindow.custom,
        customStartMinute: 1320,
        customEndMinute: 360,
      );
      expect(custom.windowStartMinute, 1320);
      expect(custom.windowEndMinute, 360);
      expect(custom.isAllDay, isFalse);
    });

    test('treats a custom window with equal ends as all day', () {
      const settings = DhikrRepeatSettingsEntity(
        window: DhikrRepeatWindow.custom,
        customStartMinute: 600,
        customEndMinute: 600,
      );
      expect(settings.isAllDay, isTrue);
    });

    test('copies and compares by value', () {
      const settings = DhikrRepeatSettingsEntity();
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

  group('DhikrRepeatSchedule', () {
    final now = DateTime(2026, 3, 10, 12);

    test('returns null while the reminder is off', () {
      expect(
        DhikrRepeatSchedule.nextFire(const DhikrRepeatSettingsEntity(), now),
        isNull,
      );
    });

    test('adds the interval around the clock', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        intervalMinutes: 30,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, now),
        DateTime(2026, 3, 10, 12, 30),
      );
    });

    test('the first reminder comes one interval after saving', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 11)),
        DateTime(2026, 3, 10, 11, 30),
      );
    });

    test('a save before the window waits for the window start', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      // Saved at 07:00 and the window opens at 10:00: the first reminder is
      // 10:00, not 10:30
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 7)),
        DateTime(2026, 3, 10, 10),
      );
    });

    test('a save whose interval ends past the window waits for the start', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.tenToTen,
        intervalMinutes: 60,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 21, 30)),
        DateTime(2026, 3, 11, 10),
      );
    });

    test('keeps the interval inside the window', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 15)),
        DateTime(2026, 3, 10, 15, 30),
      );
    });

    test('jumps to the next window start from outside', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.tenToTen,
        intervalMinutes: 30,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 10, 22, 45)),
        DateTime(2026, 3, 11, 10),
      );
    });

    test('handles a custom window that crosses midnight', () {
      const settings = DhikrRepeatSettingsEntity(
        isEnabled: true,
        window: DhikrRepeatWindow.custom,
        customStartMinute: 1320,
        customEndMinute: 360,
        intervalMinutes: 60,
      );
      expect(
        DhikrRepeatSchedule.isInsideWindow(DateTime(2026, 3, 10, 23), settings),
        isTrue,
      );
      expect(
        DhikrRepeatSchedule.isInsideWindow(
          DateTime(2026, 3, 11, 5, 59),
          settings,
        ),
        isTrue,
      );
      expect(
        DhikrRepeatSchedule.isInsideWindow(DateTime(2026, 3, 11, 12), settings),
        isFalse,
      );
      expect(
        DhikrRepeatSchedule.nextFire(settings, DateTime(2026, 3, 11, 12)),
        DateTime(2026, 3, 11, 22),
      );
    });

    test('finds the next window start on the same or the next day', () {
      expect(
        DhikrRepeatSchedule.nextWindowStart(DateTime(2026, 3, 10, 9), 600),
        DateTime(2026, 3, 10, 10),
      );
      expect(
        DhikrRepeatSchedule.nextWindowStart(DateTime(2026, 3, 10, 10), 600),
        DateTime(2026, 3, 11, 10),
      );
    });
  });
}
