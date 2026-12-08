---
name: build-and-release
description: Prepares and runs Flutter release builds (APK, AAB, IPA) and store-submission readiness checks. Enforces pre-release gates (clean git, format, analyze, tests, flavor/env config, signing and secrets safety, size check) and supports optional CI release triggers. Never ships autonomously or commits secrets/keystores. Use when preparing a release build, bumping versions, or checking store readiness. Not for local profiling (use performance) or routine coding (use coding).
---

# Build and Release

Goal: produce a verified, cleanly signed release artifact for the right flavor and environment, with store-submission readiness confirmed and zero leaked secrets.

## Step 0: Intake
1. Read `.agents/standards/project.md` (shipped platforms, flavors, env config, build commands) and `.agents/standards/git-and-workflow.md`.
2. Confirm with the developer: target platform(s) (Android APK/AAB, iOS IPA), flavor/environment, release target (internal test vs store), and version/build number (`major.minor.patch+build`).
3. Check whether releases are built locally or via an existing CI release workflow.

## Flow
| Stage | Action | Reference | Exit check |
|---|---|---|---|
| 1 Pre-release Gate | Verify clean git state, `dart format`, `flutter analyze`, `flutter test`, and no debug-only flags | `references/release-checklist.md` | All checks pass; branch/state clean |
| 2 Version & Config | Confirm/bump `pubspec.yaml` version, verify flavor `--dart-define-from-file` and signing setup | `references/release-checklist.md` | Developer approves version, config, or native edits |
| 3 Build & Inspect | Run release build (`apk` / `appbundle` / `ipa`) or trigger CI release; check size if needed | `references/release-checklist.md` | Artifact built cleanly; exact path/CI run reported |
| 4 Store & Submit | Verify store assets, release notes, and permissions/privacy disclosures; hand off for upload | `references/release-checklist.md` | Checklist complete; developer handles store submission |

## Hard rules
1. Ask first before editing `pubspec.yaml`, `android/`, `ios/`, signing/build config, CI workflows, or creating commits/tags (`AGENTS.md` Boundaries).
2. Never commit keystores (`.jks`, `.keystore`), signing certs (`.p12`, `.mobileprovision`), `.env` files, or API keys.
3. Never build a release when `flutter analyze` has warnings or `flutter test` fails.
4. Always specify explicit `--flavor` and `--dart-define-from-file` (when flavors are used) so dev/staging endpoints never ship to production.
5. Never push tags, trigger production store uploads, or claim a build works on a real device without running it.
6. Report exact build commands, flavor, version, artifact path (or CI run), and any unverified platform steps (e.g. iOS archive when not on macOS).

## Output checklist
- [ ] Clean git state, `dart format`, `flutter analyze`, and `flutter test` passed before build
- [ ] Version/build number and production flavor/env config confirmed by developer
- [ ] Secrets, keystores, and debug endpoints verified absent from repo and build
- [ ] Release artifact built (locally or via CI) and size checked if applicable
- [ ] Store assets, release notes, and permissions checklist handed to developer

## Gotchas
- **Staging URL in release build:** running `flutter build` without `--flavor` / `--dart-define-from-file` falls back to default/dev config.
- **Forgotten `+build` bump:** Play Store and App Store reject duplicate version codes (`+N`) even when `1.2.3` changed.
- **Signing leaks:** hardcoding store passwords in `build.gradle` or committing `key.properties` / keystores exposes release signing keys.
- **Missing obfuscation symbols:** using `--obfuscate` without `--split-debug-info=<dir>` loses readable crash stack traces; keep symbols for crash reporting.
- **Host OS limits:** iOS `.ipa` builds and Xcode archiving require macOS; state the block clearly instead of guessing when on Windows/Linux.
