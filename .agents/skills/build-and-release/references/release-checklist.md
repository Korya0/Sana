# Release & Store Checklist

Use during **Pre-release Gate**, **Version & Config**, **Build & Inspect**, and **Store & Submit**.

## 1. Pre-release gate commands
- `git status` (no unintended edits, untracked secrets, or leftover debug files)
- `dart format --output=none --set-exit-if-changed .`
- `flutter analyze`
- `flutter test`

## 2. Build commands (adapt flags to `project.md`)
- Android APK (internal/QA):
  `flutter build apk --release --flavor <flavor> --dart-define-from-file=config/<flavor>.json`
- Android App Bundle (Play Store):
  `flutter build appbundle --release --flavor <flavor> --dart-define-from-file=config/<flavor>.json`
- iOS IPA (macOS + Xcode required):
  `flutter build ipa --release --flavor <flavor> --dart-define-from-file=config/<flavor>.json`
- Optional obfuscation & size check:
  Add `--obfuscate --split-debug-info=build/symbols` (archive symbols, never commit) and `--analyze-size --target-platform android-arm64`.

## 3. Optional CI release mode
If the project uses a CI release workflow (configured in `ci-delivery` / `.github/workflows/`):
- Confirm branch/tag trigger rules and secrets configuration (`KEYSTORE`, store creds) with the developer before triggering.
- Verify the CI run finishes green and inspect the generated artifact/checksum from CI logs.

## 4. Store readiness handoff (developer verifies)
- [ ] App icon, splash screen, and store screenshots updated for this release
- [ ] What's New / release notes prepared for every shipped language
- [ ] Store privacy declarations match `AndroidManifest.xml` / `Info.plist` permissions
- [ ] Smoke-tested the release/profile artifact on a real device (cold start, auth, core flow)
