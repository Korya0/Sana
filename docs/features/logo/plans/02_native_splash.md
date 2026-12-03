# Plan 2: Native splash

Serves spec Part 3 (pre-Android 12 and Android 12+, light and dark by device theme).

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- Needs Plan 4 task A3 (`splash_light.png`, `splash_dark.png`).
- Independent of Plans 1 and 3.

## Known conflicts
- `pubspec.yaml` points both `image` and `image_dark` at the same `assets/native/splash.png` today, so only the background color differs between themes.
- `flutter_native_splash` regenerates `values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml`, `drawable*/launch_background.xml` and the `android12splash.png` files. Any hand edit in those files is lost on regeneration.

## Tasks

### S1: Splash config and generated resources
- **Serves:** Part 3.
- **Files:** `pubspec.yaml` (`flutter_native_splash`: `color` white, `color_dark` black, `image` `assets/native/splash_light.png`, `image_dark` `assets/native/splash_dark.png`, `android_12` with `image`, `image_dark`, `icon_background_color` white, `icon_background_color_dark` black; no branding image), generated `android/app/src/main/res/drawable*/splash.png`, `android12splash.png`, `drawable*/launch_background.xml`, `values*/styles.xml`.
- **Work:** Point the config at the new PNGs with the same size and padding, run `dart run flutter_native_splash:create`, confirm no old splash file is left and that `windowSplashScreenAnimatedIcon` and `windowSplashScreenIconBackgroundColor` in `values-v31` and `values-night-v31` match the new colors. The Android 12+ icon is masked to a circle that keeps two thirds of the canvas, so the logo must stay inside it.
- **Verify:** `flutter build apk --debug`; diff shows only the expected resource changes; the light and dark `LaunchTheme` and `NormalTheme` still differ as before.

### S2: Device check
- **Serves:** Part 3.
- **Files:** none (verification only); screenshots are collected in Plan 5.
- **Work:** Cold start in light and dark device theme on Android 11 or older and on Android 12+; check no flash of another color, no clipping by the circular mask, no old logo, and the expected mismatch when app mode differs from the device theme.
- **Verify:** Developer confirms each requirement of Part 3 before it is checked.
