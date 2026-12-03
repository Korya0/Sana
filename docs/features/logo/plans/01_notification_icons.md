# Plan 1: Notification icons

Serves spec Part 4. Small icon, large icon and the audio playback notification icon; the large icon switches light/dark by the device theme.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Needs Plan 4 task A3 (`notification_small.png`, `notification_large_light.png`, `notification_large_dark.png`).
- Shares `ic_notification` with Plan 3 (Android 13 monochrome layer): keep its silhouette shape, size and padding.

## Known conflicts
- The large icon currently reuses `ic_launcher_foreground` (`local_notification_platform.dart`), which belongs to the launcher icon and changes by app mode; it gets its own resource.
- Only the splash has `drawable-night*` today; the large icon needs new night variants.
- `audio_service` falls back to `mipmap/ic_launcher` for the playback notification (`packages/quran_library/lib/src/audio/controller/audio_ctrl.dart`), so the Quran notification shows the colored launcher icon, which Android renders as a flat white shape.
- A notification scheduled before the update keeps the drawable name it was created with, so `@drawable/ic_launcher_foreground` must stay in the build until every device has opened the new version at least once. `NotificationService.rescheduleAll` runs at startup and re-registers every reminder with the new icons.

## Tasks

### N1: Notification icon resources
- **Serves:** Part 4.
- **Files:** `android/app/src/main/res/drawable-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_notification.png` (replace, same sizes), `res/drawable-*/ic_notification_large.png` and `res/drawable-night-*/ic_notification_large.png` (add), `android/app/src/main/res/values/colors.xml` and `res/values-night/colors.xml` (notification accent color).
- **Work:** Add a notification accent color resource: green `#2E7D32` in `values`, gold `#D4AF37` in the `values-night` override. Small icon: white silhouette on transparent at the current dimensions, so it still works as the Android 13 monochrome layer. Large icon: light logo by default, dark logo in night resources, PNG only (the plugin loads a bitmap and cannot draw a vector or an adaptive icon), transparent background, same padding as today.
- **Verify:** `flutter build apk --debug` compiles resources; Android 13 themed icon still shows a silhouette (Plan 3 shares the file); the large icon is not cropped in the expanded view.

### N2: Use the new large icon in the notification platform
- **Serves:** Part 4.
- **Files:** `lib/core/services/notifications/local_notification_platform.dart`, `lib/core/services/notifications/notification_constants.dart` (drawable names as constants), `test/core/services/notifications/`.
- **Work:** Large icon uses `ic_notification_large`; the small icon stays; the accent comes from the new color resource (green in light, gold in dark device theme) instead of `ColorsLight.primary` only, so it follows the device theme when the notification is posted. Do not delete `@drawable/ic_launcher_foreground` in this plan.
- **Verify:** Unit tests updated and green; existing reminder tests pass; the accent resolves to green in a light device theme and gold in a dark one; the channel id, name, importance and sound are untouched.

### N3: Audio playback notification icon
- **Serves:** Part 4.
- **Files:** `packages/quran_library/lib/src/audio/controller/audio_ctrl.dart` (`AudioServiceConfig`).
- **Work:** Set `androidNotificationIcon: 'drawable/ic_notification'` so the Quran playback notification uses the new silhouette instead of the colored launcher mipmap. `@mipmap/ic_launcher` stays in the build as the application icon and as a fallback.
- **Verify:** Start playback, open the shade: the media notification shows the silhouette, not a colored square; playback and its controls are unchanged.

### N4: Device check
- **Serves:** Part 4.
- **Files:** none (verification only); screenshots are collected in Plan 5.
- **Work:** Fire a reminder in light and dark device theme on Android 12+ and on an older version if available; check the accent circle color per theme (green light, gold dark), the status bar, the expanded view, the audio notification, and a reminder that was scheduled before the update. Open Settings > Notifications > Notification history and confirm that a notification posted before the update keeps its old large icon while a new one shows the new icons.
- **Verify:** Developer confirms each requirement of Part 4 before it is checked.
