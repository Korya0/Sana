# Dhikr repeat status

## Done
- Settings entity, window and interval rules, local storage with schema version.
- Native chain: `DhikrRepeatScheduler`, `DhikrRepeatReceiver`, `DhikrRepeatBootReceiver`, one notification channel per sound.
- Screen: switch with status line, three sounds with preview, interval stepper, activation window, the compact permission row.
- Layout matches the approved board frame by frame (D-011), including the centred Home card, the app bar info button and the approved motion.
- Every state is asserted to scroll only when its content is taller than the screen, at 400x900, 360x640 and 412x915 with text scale 1, 1.3 and 2: a page that fits keeps a zero extent and does not move under a drag, and a page that does not fit reveals its last row at the end of the scroll. The Home card is asserted not to scroll at the same sizes.
- Second board pass: the play disc sits on the row's outer edge with the label and length grouped at the row's start (the board's order), the disc is 24 px, the stepper discs are 32 px, and the off switch keeps a visible knob.
- Save confirmation notification with the chosen sound, and the first reminder one interval after the save (or at the window start).
- A resync on open or resume keeps a pending alarm that is still in the future, so opening the app cannot push the reminder back forever.
- Home entry card under the reading section.
- Brand follows the app: green primary in light mode, gold in dark (D-009); the failure state's retry button stays on the first screen.
- Three bundled sounds under `android/app/src/main/res/raw/`.

## In progress
- Nothing open on the code side.
- Open for the developer: nothing on the code side. The open custom window and a permission card both fit one screen at 400x900 now that the slot card is gone.

## Open question for the developer
- `spec.md:17` («A slot meter showing the app-wide 30-notification budget») and `spec.md:50` (the 25-slot ceiling notice) describe the meter this branch removed on his instruction (D-012). `spec.md` is his file and was not edited; those two lines need his edit.
- The board draws the sound rows and the window rows about 35 px tall. The branch keeps 48 px: `AppPressable` floors a tap target at 48 and `ui.md:93` requires it, so the row height follows the standard, not the board.
- On the selected gold row the board uses white text and a white play ring (2.10:1). The branch keeps the ink foreground and the white disc (21:1) from the earlier review finding; the board's white-on-gold is the one board detail left on purpose.
- `spec.md:38` says the preview button switches to a pause icon. The approved board (frame 4) shows a stop square, and the row now shows `AppIcons.stop` to match the board. `spec.md` was not edited; the developer decides whether the spec line or the board wins.

## Next
- Developer check on a device: the save confirmation and its sound, preview playback, permission flow, a window that crosses midnight, and a reboot while the reminder is on.
- Merge by the developer.

## Decisions
- D-001 to D-012 in `README.md`; D-008 of the notifications service in `services/notifications/README.md`.

## Commands to resume
- `flutter analyze`
- `flutter test test/features/dhikr_repeat`
- `flutter test test/core/services/notifications test/core/router`
