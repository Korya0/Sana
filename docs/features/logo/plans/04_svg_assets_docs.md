# Plan 4: SVG logo and native asset exports

Serves spec Part 1 and supplies the assets for Parts 2, 3 and 4. **This plan goes first:** the other three plans depend on tasks A2 and A3.

Feature: `docs/features/logo/spec.md` (one spec, one README). Branch `feature/dynamic-app-icon`. Android only. Tasks are small steps inside the plan; the whole plan is executed and lands as a single commit. No code before the developer approves the spec and plans. Execution order across plans: Plan 4 first, then Plans 1, 2 and 3 (independent of each other), then Plan 5 last.

## Docs rules that apply
- Naming (`docs/architecture/01_naming.md`): `snake_case.dart` files; services without `I` prefix, `Service` / `Impl`; constants and variables `lowerCamelCase`; booleans read as conditions; tests `<file>_test.dart`; DI `setup<Name>Dependencies(sl)`.
- Constants (`03_code_conventions.md`): no raw string literals as keys (channel, method, drawable and alias names go in constants files; asset paths in `AppAssets`). User-facing text goes in `AppStrings` (this feature adds none).
- Errors (`02_logging_and_errors.md`): every service call returns `Result<T>`; no raw exception leaks up; one place logs (Crashlytics).
- Shared code in `core/`; no cross-feature imports. Short comments only, none above classes.
- Tests: cover every public method, success and failure paths, assert the effect.
- Docs: update `docs/features/logo/` in the same commit as behavior changes; README stays `In development` while the spec exists; check a requirement `[x]` only after the developer verifies it; screenshots are taken by the developer under `screenshots/logo/<screen>_<state>_<light|dark>.png`.

## Dependencies
- None for A1 to A3.
- Plans 1, 2 and 3 depend on A3, and Plan 5 depends on all of them.

## Tasks

### A1: Feature docs (already added)
- **Serves:** all Parts (docs).
- **Files:** `docs/features/logo/spec.md`, `docs/features/logo/README.md`, `docs/features/logo/plans/`, `docs/features/README.md` (the Logo line).
- **Work:** None. The docs landed in the review commit before this plan. Confirm the index row, the plan links and the status `In development` are correct.
- **Verify:** Links in the index and in the README resolve; the spec matches the template.

### A2: Logo SVG files
- **Serves:** Part 1.
- **Files:** `assets/svgs/logo_light.svg`, `assets/svgs/logo_dark.svg` (add), `assets/svgs/logo.svg` (delete), `lib/core/constants/app_assets.dart` (`logoLight`, `logoDark` replace `logo`).
- **Work:** Recolor the current logo with the approved colors (light: crescent `#2E7D32`, dome and wordmark `#D4AF37`; dark: whole logo `#D4AF37`), transparent, same viewBox and shapes, no embedded metadata.
- **Verify:** Open both in a browser and in the app on light and dark surfaces; `flutter analyze`.

### A3: Source PNG exports for native assets
- **Serves:** Parts 2, 3, 4.
- **Files:** `assets/native/` new files: `app_icon_light.png`, `app_icon_dark.png`, `icon_foreground_light.png`, `icon_foreground_dark.png`, `splash_light.png`, `splash_dark.png`, `notification_small.png` (white silhouette), `notification_large_light.png`, `notification_large_dark.png`. Keep `assets/native/app_icon.png` and `assets/native/splash.png` until Plan 3 and Plan 2 stop using them for iOS and web.
- **Work:** Export from the A2 SVGs with the same canvas sizes and padding as the current files: icon 1024, splash 1152, launcher foreground 432 at xxxhdpi with the 16% inset kept, notification small 96 at xxxhdpi. The splash image must keep the logo inside the circle the Android 12+ mask shows (two thirds of the canvas). The notification small icon is also the monochrome layer, so it is a white silhouette on transparent with no background.
- **Verify:** Compare canvas size and padding against the old files; view each on transparent and colored backgrounds; open the splash PNG with a circular mask applied to confirm nothing is cut.
