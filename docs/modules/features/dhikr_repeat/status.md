# Dhikr repeat status

## Done
- Settings entity, window and interval rules, local storage with schema version.
- Native chain: `DhikrRepeatScheduler`, `DhikrRepeatReceiver`, `DhikrRepeatBootReceiver`, one notification channel per sound.
- Screen: slots, switch with status line, three sounds with preview, interval stepper, activation window, compact permission cards, budget limit notice.
- Home entry card under the reading section.
- Three bundled sounds under `android/app/src/main/res/raw/`.

## In progress
- Nothing open on the code side.

## Next
- Developer check on a device: preview playback, permission flow, a window that crosses midnight, and a reboot while the reminder is on.
- Merge by the developer.

## Decisions
- D-001 and D-002 in `README.md`; D-008 in `services/notifications/README.md`.

## Commands to resume
- `flutter analyze`
- `flutter test test/features/dhikr_repeat`
