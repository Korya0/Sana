# Plan 1: Notification icons

Serves spec Part 4. Small icon and large icon; the large icon switches light/dark by the device theme.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 (tasks A1-A3) first, then Plans 1, 2 and 3 (independent of each other), then Plan 4 task A4 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Needs Plan 4 task A3 (PNG exports: `notification_small.png`, `notification_large_light.png`, `notification_large_dark.png`).
- Shares `ic_notification` with Plan 3 (Android 13 monochrome layer): keep its silhouette shape, size and padding.

## Known conflicts
- The large icon currently reuses `ic_launcher_foreground` (`local_notification_platform.dart`), which belongs to the launcher icon and changes by app mode; it gets its own resource.
- Only the splash has `drawable-night*` today; the large icon needs new night variants.

## Tasks

### N1: Notification icon resources
- **Serves:** Part 4.
- **Files:** `android/app/src/main/res/drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_notification.png` (replace, same sizes), `res/drawable-*/ic_notification_large.png` and `res/drawable-night-*/ic_notification_large.png` (add).
- **Work:** Small icon: white silhouette on transparent at the current dimensions. Large icon: light logo by default, dark logo in night resources.
- **Verify:** `flutter build apk --debug` compiles resources; Android 13 themed icon still shows a silhouette (Plan 3 shares the file).

### N2: Use the new large icon in the notification platform
- **Serves:** Part 4.
- **Files:** `lib/core/services/notifications/local_notification_platform.dart`, `lib/core/services/notifications/notification_constants.dart` (drawable names as constants), `test/core/services/notifications/`.
- **Work:** Large icon uses `ic_notification_large`; small icon and the accent `ColorsLight.primary` (`#2E7D32`) stay.
- **Verify:** Unit tests updated and green; existing reminder tests pass.

### N3: Device check
- **Serves:** Part 4.
- **Files:** none (verification only); screenshots are collected in Plan 4 task A4.
- **Work:** Fire a reminder in light and dark device theme on Android 12+ and an older version if available; check status bar, expanded view, old scheduled reminders after update.
- **Verify:** Developer confirms each requirement of Part 4 before it is checked.
