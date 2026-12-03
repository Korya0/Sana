# Plan 5: Screenshots, verification and feature lock

Serves spec Part 5 and closes the feature. **This plan goes last:** it needs Plans 1, 2 and 3 merged.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Plans 1, 2 and 3 are merged.

## Tasks

### B1: Screenshots
- **Serves:** Part 5.
- **Files:** `screenshots/logo/`.
- **Work:** Ask the developer for: launcher light and dark, app drawer, splash light and dark on Android 12+ and on Android 11 or older, notification light and dark (collapsed and expanded), the audio playback notification, the Settings app icon and the notification history, and the two SVGs. Name them `<screen>_<state>_<light|dark>.png`, replace the old ones, and reference them from the root `README.md` and this feature's `README.md`.
- **Verify:** Every file opens and matches its name.

### B2: Device matrix
- **Serves:** Part 5, all Parts.
- **Files:** none (verification only).
- **Work:** Run the checks in this order and record the result per device:
  1. Fresh install on Android 11 or older, Android 12, Android 13+ in light and dark: one light icon, the switch on the first pause, the splash, the notification icons.
  2. Update over the current Play build: the app is not removed, its data and reminders survive, the home screen keeps one icon, and the icon resolves on the first pause.
  3. `SM A226B` with Samsung One UI, plus a second launcher: the home-screen shortcut is kept, the icon position does not change, the app is not closed, the recents entry stays.
  4. Quran audio playing while the alias switches: playback and the media notification continue.
  5. A reminder scheduled before the update: it still fires, with the new icons after the first launch.
  6. Settings, app info, recents, the share sheet, the notification history and the Play listing: each shows the icon the Behavior matrix says it should.
  7. App data cleared, and a restore to a second device: the icon is light and corrects at the first pause.
- **Verify:** Every row passes, or the failure is written into the spec's Open Questions with what the user sees.

### B3: Feature lock
- **Serves:** Part 5.
- **Files:** `docs/features/logo/spec.md`, `docs/features/logo/README.md`, root `README.md`.
- **Work:** Check each requirement only after the developer's verification, update `Last reviewed`, set the spec status, confirm the README stays `In development` while the spec is open, and make sure the docs match the code. Leave the approved logo look unchanged.
- **Verify:** Every requirement maps to a verified check; no requirement is checked without a device result.

### B4: Build checks
- **Serves:** Part 5.
- **Files:** none.
- **Work:** `flutter analyze`, `flutter test`, the integration tests, `flutter build appbundle`, and a manifest check that exactly one launcher entry is enabled by default and that `@mipmap/ic_launcher` and `@drawable/ic_launcher_foreground` still exist in the build.
- **Verify:** All commands pass; the release bundle contains the two aliases and the static icons.
