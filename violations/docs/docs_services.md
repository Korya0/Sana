# docs services violations

- Owner: `tests-docs-config`
- Scope: `docs/modules/services/**` (location, logo, notifications: README and spec)
- Size: 6 files, 805 lines
- Base commit: `375022d33446b48446f8790e369be9b108782761`
- Rule index, severity key and row format: `violations/README.md`
- Status: audited (2026-12-11)

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 5 |
| minor | 10 |
| nit | 1 |
| doc | 8 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| DSV-001 | `docs/modules/services/notifications/README.md:10`, `docs/modules/services/notifications/README.md:132` | `DOC-PRINC` | major | The out-of-scope line and D-008 both say the Salawat reminder "ships three bundled sounds"; `android/app/src/main/res/raw/` holds four (`salawat_nabi_1` to `salawat_nabi_4`), `SalawatRepeatSound` exposes four, and the salawat README and root README both say four | Change both lines to four and name the default (`salawat_nabi_4`) |
| DSV-002 | `docs/modules/services/notifications/README.md:42`, `docs/modules/services/notifications/README.md:51`, `docs/modules/services/notifications/README.md:72` | `DOC-PRINC` | minor | Three places say reminders are capped at 30 and that `canAdd` rejects the 30th; `NotificationBudget.schedulableLimit` is 25 (30 total minus the 5 kept for the adhan) and that is what `canAdd` compares against | State 25 schedulable out of 30, and describe the reserve once |
| DSV-003 | `docs/modules/services/notifications/README.md:42` | `DOC-PRINC` | minor | The consuming-features guidance tells features to "pass your feature's `ownerLimit`"; neither `NotificationService.schedule` nor `NotificationBudget.canAdd` takes such a parameter, and the same README says Azkar does not pass one (line 146) | Remove the instruction or name the mechanism that actually enforces a per-feature share |
| DSV-004 | `docs/modules/services/notifications/README.md:77` | `DOC-PRINC` | major | The edge-case list says `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` "is not declared yet, so the system dialog may not open"; it is declared at `android/app/src/main/AndroidManifest.xml:18` | Delete the caveat, or narrow it to what is actually still missing |
| DSV-005 | `docs/modules/services/notifications/spec.md:45`, `docs/modules/services/notifications/spec.md:81` | `DOC-SPEC-6` | major | `[x]` "The app does not add or ship a custom notification sound", and the Out of Scope list says a custom sound is out of scope, while four mp3s ship in `res/raw` for the salawat reminder and D-008 blesses exactly that | Amend the requirement and the Out of Scope line to the D-008 exception instead of leaving a checked box the code contradicts |
| DSV-006 | `docs/modules/services/notifications/spec.md:55` | `DOC-SPEC-5` | major | `[x]` claims "A full integration test suite covers permission, scheduling, cancellation and rescheduling flows"; no `integration_test/` exists and the service README states that plainly (line 142) | Uncheck it and keep the proposed journeys listed below it |
| DSV-007 | `docs/modules/services/notifications/spec.md:3` | `DOC-LIFE` | minor | The spec status is "Production (confirmed 2026-11-29)" while the README status is "In development", reset 2026-12-07; the lifecycle rule pairs a live spec with an `In development` README | Give the pair one status and keep the reset history in the revision note |
| DSV-008 | `docs/modules/services/notifications/README.md:68` | `DOC-PRINC` | minor | "The notification channel id is `azkar_reminders` for every consumer" contradicts D-008 in the same file (one versioned channel per salawat sound) and the salawat feature, which posts on its own channels | Scope the sentence to the shared reminder channel and name the salawat exception |
| DSV-009 | `docs/modules/services/notifications/README.md:78` | `DOC-PRINC` | minor | "`AppStateView.exactAlarm` and `AppStateView.batteryOptimization` exist but no consumer opens them yet"; `salawat_repeat_permission_bottom_sheet.dart:128` and `:136` open both | Update the note, since the salawat permission sheet is a consumer |
| DSV-010 | `docs/modules/services/notifications/README.md:146` | `DOC-PRINC` | minor | The azkar budget is described as "five categories with one reminder each per day"; the code caps five eligible categories in total (`maxCategoriesWithReminder = 5`) and says nothing about a daily reset | Say five categories, one reminder each, no daily reset |
| DSV-011 | `docs/modules/services/location/README.md:9` | `DOC-PRINC` | minor | The permanent README's Goal is "Pending confirmation in `spec.md`", and the spec's Goal has been "Pending: proposed wording" since 2026-11-28; a shipped README carries a placeholder where the rule asks for the goal carried over from the spec | Take one of the two proposed phrasings in the spec's Open Questions and use it in both files |
| DSV-012 | `docs/modules/services/location/spec.md:47` | `DOC-SPEC-5` | major | `[x]` claims "A full integration test suite covers permission, success, denial, service-off and no-fix flows", while line 59 of the same file says no integration tests exist in the repository | Uncheck it; keep the "covered indirectly" note |
| DSV-013 | `docs/modules/services/location/spec.md:46` | `DOC-TRUTH` | minor | `[x]` claims "every location service file has complete unit and widget test coverage"; `test/core/services/location/` holds only `location_service_impl_test.dart`, so `geolocator_location_platform.dart`, `location_platform.dart` and `location_fix.dart` have no direct test | Name the files that are covered, or add tests for the adapter |
| DSV-014 | `docs/modules/services/location/spec.md:3` | `DOC-LIFE` | minor | The spec status is "Production (confirmed 2026-11-28)" while the README status is "In development", reopened 2026-12-07, and the spec's own revision line records the mismatch without resolving it | Set one status for the pair |
| DSV-015 | `docs/modules/services/logo/README.md:12` | `DOC-README` | minor | Sources of Truth lists eight entries (two `res/` rows, the manifest, three Dart files, a Kotlin file and two asset files); the rule allows 3 to 6 | Merge the asset and resource rows into one each |
| DSV-016 | `docs/modules/services/logo/README.md:196` | `DOC-SHOTS` | nit | The README renders the six logo screenshots and then repeats them as an unchecked "Screenshots (expected)" checklist, so the same six files are both delivered and pending | Delete the checklist and keep the rendered gallery |
| DSV-017 | `docs/modules/services/logo/README.md:13-19` | `DOC-README` | doc | Sources of Truth lists seven files; the standard caps it at 3 to 6 | Fold the asset and manifest lines into one, or drop the SVG/pubspec line |
| DSV-018 | `docs/modules/services/logo/README.md:1-221` | `DOC-README` | doc | The README is 221 lines against the 80-200 typical size, with an 11-decision log and a 20-row behavior matrix inline | Move the decisions to `services/logo/decisions.md` (the standard allows the split past ~300 lines of README) or trim the matrix |
| DSV-019 | `docs/modules/services/logo/` | `DOC-LAYOUT` | doc | The service folder in `lib/` is `app_icon` and the code names every type `AppIcon*`, while the doc folder and the index call it `logo`; one name per concept is the rule, and the index row reads "Logo (app icon)" to bridge the gap | Rename the doc folder to `services/app_icon/` and update `docs/modules/README.md` and the links |
| DSV-020 | `.agents/standards/project.md:17` | `PROJ-DEC` | doc | The per-project decision table records "Backend / Firebase: Firebase (`firebase_core`, `firebase.json`)" with the reason "Notifications and platform config", but notifications are fully local (`flutter_local_notifications`) and no Firebase code runs, so the decision describes a backend the app does not have | Change the row to "none" (and the reason with it), or implement the service the row claims |
| DSV-021 | `docs/modules/services/location/spec.md:18` | `DOC-SPEC-5` | doc | `[x]` "The app checks permission status before every location request" is not backed: `getCurrentLocation` has no guard (LOC-004), and only the Qibla cubit checks before calling | Uncheck it, or implement the guard in the service and keep it checked |
| DSV-022 | `lib/core/services/notifications/key_value_notification_store.dart:73` | `PROJ-ID` | doc | The map entry uses a Dart 3.9 null-aware element (`?item.payload`), the only occurrence in `lib/`, while `pubspec.yaml:8` and `project.md:8` pin Dart `^3.8.1`; the stated minimum SDK cannot compile this file | Raise the pinned SDK (pubspec and `project.md`) or drop the syntax |
| DSV-023 | `docs/modules/services/notifications/README.md:74`, `:75` | `DOC-README` | doc | Two sections describe `cancelByOwner` ("continues after a failure and saves the remaining list"); the service has only `cancel(String id)` | Replace both references with `cancel` and describe what it actually does |
| DSV-024 | `docs/modules/services/notifications/README.md:75` | `DOC-README` | doc | The README states `hasNotificationPermission`, `canScheduleExact` and `requestExactAlarms` "still pass platform errors to the caller"; all three catch and return `false`/`void` (lines 44-98) | Rewrite the line to say they log and degrade like the rest |

## Dismissed (checked, not a violation)

| Location | Rule | Why not a violation |
|---|---|---|
| `docs/modules/services/notifications/README.md:55` | `DOC-PRINC` | The FNV-1a platform id, the `_nextOccurrence` window and the weekday-to-repeat mapping were checked in `app_notification.dart` and `notification_service.dart` and match the text |
| `docs/modules/services/notifications/spec.md:38` | `DOC-PRINC` | The timezone claim holds at the level the code implements it: `local_notification_platform.dart:33` sets the local location from `flutter_timezone` and schedules through `tz.TZDateTime` |
| `docs/modules/services/notifications/README.md:148` | `DOC-PRINC` | `SCHEDULE_EXACT_ALARM` is declared at `AndroidManifest.xml:15`, as the note says |
| `docs/modules/services/location/README.md:45` | `DOC-PRINC` | The 12 second limit is real: `geolocator_location_platform.dart:35` passes `timeLimit: AppDurations.s12` |
| `docs/modules/services/location/README.md:38` | `DOC-PRINC` | Typed failures, the single log at the boundary and the pass-through of an existing `Failure` match `location_service_impl.dart` |
| `docs/modules/services/logo/README.md:52` | `DOC-PRINC` | The behaviour matrix was spot-checked against the manifest: `android:icon="@mipmap/ic_launcher"`, the two launcher aliases, no `VIEW` filter outside `<queries>`, and the v26/v33 monochrome split all match |
| `docs/modules/services/logo/README.md:79` | `DOC-PRINC` | The claim that the notification large masters are byte-identical to the launcher foregrounds is true (`md5sum` matches for both the light and the dark pair) |
| `docs/modules/services/logo/README.md:90` | `DOC-PRINC` | `pubspec.yaml` bundles `assets/svgs/`, `assets/json/azkar/` and `shorebird.yaml`, and not `assets/native/`, exactly as described |
| `docs/modules/services/notifications/README.md:9` | `DOC-SPEC-4` | Leaving the Goal pending in the spec is what the rule asks; the violation recorded above is the same placeholder surviving into the shipped README |

## Notes for the next auditor

- Notifications is the weakest doc set in this scope: one stale manifest claim, one wrong cap, one wrong sound count, one wrong parameter name and two checked boxes the repository cannot support.
- The two service specs both claim production status while their READMEs were reopened, and both claim integration coverage that does not exist; the pattern is the same one recorded for the feature specs.
- The logo README is the strongest doc in the repository: its behaviour matrix, edge cases and change checklist all matched the code and the resources when checked.
