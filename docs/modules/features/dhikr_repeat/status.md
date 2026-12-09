# Dhikr repeat status

## Done
- Settings entity, window and interval rules, local storage with schema version.
- Native chain: `DhikrRepeatScheduler`, `DhikrRepeatReceiver`, `DhikrRepeatBootReceiver`, one notification channel per sound.
- Screen: slots, switch with status line, three sounds with preview, interval stepper, activation window, the app's own permission state view, budget limit notice.
- Save confirmation notification with the chosen sound, and the first reminder one interval after the save (or at the window start).
- A resync on open or resume keeps a pending alarm that is still in the future, so opening the app cannot push the reminder back forever.
- Home entry card under the reading section.
- Brand follows the app: green primary in light mode, gold in dark (D-009); the failure state's retry button stays on the first screen.
- Three bundled sounds under `android/app/src/main/res/raw/`.

## In progress
- Nothing open on the code side.
- Open for the developer: the permission card, the custom window and the budget notice each add height, so the page scrolls at 400x900 (spec Part 2 asks for one screen with no scrolling). Nothing is clipped and every row is reachable; the fix would be a shorter state view, which is a shared widget.

## Next
- Developer check on a device: the save confirmation and its sound, preview playback, permission flow, a window that crosses midnight, and a reboot while the reminder is on.
- Merge by the developer.

## Decisions
- D-001 to D-009 in `README.md`; D-008 of the notifications service in `services/notifications/README.md`.

## Commands to resume
- `flutter analyze`
- `flutter test test/features/dhikr_repeat`
- `flutter test test/core/services/notifications test/core/router`
