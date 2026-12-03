# Plan 3: Launcher icon and theme-mode switching

Serves spec Part 2. Light and dark launcher icons, switched when the app leaves the screen according to ThemeMode (default System).

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 (tasks A1-A3) first, then Plans 1, 2 and 3 (independent of each other), then Plan 4 task A4 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Needs Plan 4 task A3 (`app_icon_*.png`, `icon_foreground_*.png`).
- Shares `ic_notification` with Plan 1 (monochrome layer in `mipmap-anydpi-v33`): keep it referenced in both new v33 files.

## Known conflicts
- `res/values/colors.xml` has `ic_launcher_background` `#000000` while `pubspec.yaml` `flutter_launcher_icons` uses `#ffffff`. Resolution: `ic_launcher_background_light` `#FFFFFF` and `ic_launcher_background_dark` `#000000`; the single old value is removed.
- `MainActivity` owns the LAUNCHER filter today; it moves to two `activity-alias` entries.
- Native changes cannot ship through Shorebird; a full store release is needed.

## Tasks

### L1: Launcher icon resources (light and dark)
- **Serves:** Part 2.
- **Files:** `flutter_launcher_icons-light.yaml`, `flutter_launcher_icons-dark.yaml` (new; Android names `ic_launcher_light`, `ic_launcher_dark`), `pubspec.yaml` (remove the old Android generation), `res/mipmap-*/ic_launcher_{light,dark}*.png`, `res/mipmap-anydpi-v26/ic_launcher_{light,dark}.xml`, `res/mipmap-anydpi-v33/ic_launcher_{light,dark}.xml`, `res/values/colors.xml`.
- **Work:** Same 16% inset and sizes as today; monochrome layer stays `@drawable/ic_notification`; delete old `ic_launcher*` files once unreferenced.
- **Verify:** Adaptive icon preview with circle, squircle and square masks; `flutter build apk --debug`.

### L2: Two launcher entries in the manifest
- **Serves:** Part 2.
- **Files:** `android/app/src/main/AndroidManifest.xml`.
- **Work:** Remove the LAUNCHER filter from `MainActivity`; add `activity-alias` `.IconLight` (enabled, default) and `.IconDark` (disabled), each with its own icon, the same label and the MAIN/LAUNCHER filter, `targetActivity` `.MainActivity`.
- **Verify:** Fresh install shows exactly one light icon; opening the app and tapping a notification work.

### L3: Native switch handler
- **Serves:** Part 2.
- **Files:** `android/app/src/main/kotlin/com/sana/muslim/app/MainActivity.kt` (or a new `AppIconChannel.kt`).
- **Work:** Method channel with one method taking `light` or `dark`: enable that alias, disable the other with `DONT_KILL_APP`, skip when already set, return success or an error code.
- **Verify:** Temporary debug call on a device: one icon visible, app not killed.

### L4: Dart icon service
- **Serves:** Part 2.
- **Files:** `lib/core/services/app_icon/app_icon_constants.dart`, `app_icon_platform.dart`, `method_channel_app_icon_platform.dart`, `app_icon_service.dart`, `default_app_icon_service.dart`, DI in `lib/core/di/` wired from `app_initializer.dart`, tests in `test/core/services/app_icon/`.
- **Work:** `AppIconVariant { light, dark }`; `Future<Result<void>> apply(AppIconVariant)`; channel, method and alias names in constants; platform errors mapped to a failure type.
- **Verify:** Unit tests for success and failure with a fake platform.

### L5: Sync with ThemeMode when the app leaves the screen
- **Serves:** Part 2.
- **Files:** a lifecycle binding under `lib/core/widgets/` (a `WidgetsBindingObserver`, like `volume_counter_binding.dart`), `lib/sana_app.dart` (mount it), tests.
- **Work:** On `paused`, `hidden` or `detached`, resolve `ThemeCubit.currentMode` (System uses `PlatformDispatcher.platformBrightness`) and call `AppIconService.apply`; do nothing on resume or on a foreground theme change; failures are silent for the user and reported once to Crashlytics.
- **Verify:** Widget tests per mode and lifecycle state.

### L6: Integration test and device check
- **Serves:** Part 2.
- **Files:** `integration_test/logo_flow_test.dart`.
- **Work:** Flow test: change theme mode, background the app, assert the service call per mode. Manual pass on `SM A226B` for launcher side effects (shortcut kept, app not closed, audio and reminders unaffected, one icon only).
- **Verify:** `flutter test integration_test/logo_flow_test.dart`, `flutter test`, `flutter analyze` clean; developer confirms Part 2.
