# Salawat repeat status

## Done
- Settings entity, window and interval rules, local storage with schema version.
- Native chain: `SalawatRepeatScheduler`, `SalawatRepeatReceiver`, `SalawatRepeatBootReceiver`, one notification channel per sound.
- Screen: switch with status line, three sound tiles (one tap picks and plays), interval stepper, activation window, the compact permission row.
- The screen holds a draft and writes only when «حفظ» in the app bar runs (D-013); that action is dead until the draft differs and passes validation (D-014).
- Turning the reminder on offers the missing permissions in a bottom sheet built on the app's reminder pattern, and either answer continues (D-015).
- Layout matches the approved board frame by frame (D-011), including the centred Home card, the app bar info button and the approved motion.
- Every state is asserted to scroll only when its content is taller than the screen, at 400x900, 360x640 and 412x915 with text scale 1, 1.3 and 2: a page that fits keeps a zero extent and does not move under a drag, and a page that does not fit reveals its last row at the end of the scroll. The Home card is asserted not to scroll at the same sizes.
- Second board pass: the play disc sits on the row's outer edge with the label and length grouped at the row's start (the board's order), the disc is 24 px, the stepper discs are 32 px, and the off switch keeps a visible knob.
- Save confirmation notification with the chosen sound, and the first reminder one interval after the save (or at the window start).
- A resync on open or resume keeps a pending alarm that is still in the future, so opening the app cannot push the reminder back forever.
- Home entry card under the reading section.
- Brand follows the app: green primary in light mode, gold in dark (D-009); the failure state's retry button stays on the first screen.
- Three bundled sounds under `android/app/src/main/res/raw/`.
- Notification tap opens the screen over Home (back returns Home), like the azkar handler; the native launch intent carries the plugin's `SELECT_NOTIFICATION` action so the payload is forwarded on cold and warm launches.
- Feature renamed from DhikrRepeat to SalawatRepeat everywhere (folders, classes, strings, route, native channel/prefs/classes, docs and tests); persisted values use the new names, so a reminder enabled by a dev build before the rename must be turned on again once.
- Constants audit fixes: dead tokens and duplicate strings removed across the core constants files, feature DI and routers moved to the `core/di/features/` and `core/router/features/` wiring folders called from the injector, and role-named size tokens replaced by value tokens (`w640`, `w260`, `icon34`, ...).
- Theme/widgets cleanup per developer decisions: `surfaceBrandMuted` removed (chosen rows fill with `primary`), dead `AppPermissionCard`, dead text styles and dead palette fields removed, `AppSelectionMark` reduced to its tinted form, icon names unified (`add`/`addCircle`/`minus`/`minusCircle`, `house` removed), `AppSectionHeader` accent bar always shown with a unified title style, and `AppStateView` split into per-widget files in `core/widgets/states/`.
- Domain/cubit cleanup per developer decisions: the test-only `SalawatRepeatSchedule` mirror and the unused `nextFireAt` state plumbing removed, interval and custom-default bounds moved onto the settings entity (data constants and validation delegate to it), the dead `labelForMoment` time helper removed, and the cubit's permission actions extracted into the `SalawatRepeatPermissions` mixin.
- Docs refreshed to match the code (2026-12-11): the feature README's purpose, state/UI, edge cases and tap flow now describe the shipped screen; D-010/D-011/D-015 marked superseded and D-017 marked superseded in part, with new D-018 (permission sheet gates enabling), D-019 (primary fill), D-020 (always-on accent header) and D-021 (fourth sound default) recording the later decisions; `spec.md` realigned without any `[x]`; project `decisions.md` D-002 updated to the current token constructions.

## In progress
- Nothing open on the code side.
- Open for the developer: nothing on the code side. The open custom window and a permission card both fit one screen at 400x900 now that the slot card is gone.

## Open question for the developer
- The spec conflicts below were resolved by the 2026-12-11 docs refresh: `spec.md` was realigned with the shipped code (four sounds, draft-then-save, tiles, permission sheet) without marking any `[x]`; the notes under this heading are kept as the record of what disagreed.
- `spec.md` lines 15, 43 and 45 say a setting is saved as soon as it changes, and line 34 names the range line «الحفظ تلقائي». The screen now saves only on «حفظ» (D-013) and the line no longer says it. `spec.md` is his file and was not edited.
- `spec.md:38` says the preview button switches to a pause icon, and the row copy carries a duration. The tiles have neither a preview button nor a duration (D-016). `spec.md` was not edited.
- `spec.md:34` also names the question line «كل كم دقيقة يصلك التذكير» and the range line with «الحفظ تلقائي»; the approved render replaced them with the card title «تكرار التنبيه (بالدقائق)» and the range paragraph (D-017).
- The approved renders win over the board (D-017): the interval card is second with its title and paragraph inside, the enable card is titled «تفعيل التذكير», the window rows mark only the chosen one and have no hint line, and the section titles drop the accent bar in this feature.
- The render's measurements are now in the build (D-017): window rows are 56 dp tall with 9 dp gaps, the chosen row fills with the primary brand colour `primary` (developer decision superseding the render's muted `surfaceBrandMuted`, which was removed; the chosen label uses `textOnPrimary` so it stays readable on the gold dark primary), the gaps between cards are 36 dp of layout so the header ink lands at the render's 37.5 dp, a section header sits 17 dp above its content, the interval card keeps a 12 dp gap above the stepper, and the status card's vertical padding is 12 dp, which with the toggle's 48 dp tap target puts it at the render's 78 dp. The chosen row's mark is the render's small circle with a dark tick (18 dp, `AppSize.icon12` tick) in the brand colour at the row's far edge. The interval pill is 170 x 38 dp on the sunken surface fill with full-height hairlines and 12 dp glyphs; at the 15-minute floor the minus keeps the app's disabled styling, which is why it greys there while the render, drawn at a mid value, shows both glyphs in gold. The 56 dp rows stay above the 48 dp tap floor, so no accessibility rule is bent.
- The info dialog is gone with the info button (D-014). `spec.md` does not mention it, so nothing to edit there.
- `spec.md:17` («A slot meter showing the app-wide 30-notification budget») and `spec.md:50` (the 25-slot ceiling notice) describe the meter this branch removed on his instruction (D-012). `spec.md` is his file and was not edited; those two lines need his edit.
- The board draws the sound rows and the window rows about 35 px tall. The branch keeps 48 px: `AppPressable` floors a tap target at 48 and `ui.md:93` requires it, so the row height follows the standard, not the board.
- On the selected row the board uses white text and a white play ring (2.10:1). The window row's label uses `textOnPrimary` on the primary fill (white in light, black on the gold dark primary), above the 4.5 floor in both themes. The sound tile keeps the brand label on its tinted fill rather than the board's white-on-gold, which is the one board detail left on purpose.
- `spec.md:38` says the preview button switches to a pause icon. The approved board (frame 4) shows a stop square, and the row now shows `AppIcons.stop` to match the board. `spec.md` was not edited; the developer decides whether the spec line or the board wins.

## Next
- Developer check on a device: the save confirmation and its sound, preview playback, permission flow, a window that crosses midnight, and a reboot while the reminder is on.
- Merge by the developer.

## Decisions
- D-001 to D-012 in `README.md`; D-008 of the notifications service in `services/notifications/README.md`.

## Commands to resume
- `flutter analyze`
- `flutter test test/features/salawat_repeat`
- `flutter test test/core/services/notifications test/core/router`
