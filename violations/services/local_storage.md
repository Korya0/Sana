# Violations — local_storage

Scope: `lib/core/services/local_storage/**` (3 files, 73 lines) and `test/core/services/local_storage/**` (1 file, 30 lines).
Base: `final/refactor` @ `375022d33446b48446f8790e369be9b108782761`.

## Summary

| Severity | Count |
|---|---|
| blocker | 0 |
| major | 0 |
| minor | 5 |
| nit | 1 |
| doc | 0 |
## Violations

| # | Location | Rule | Severity | Violation | Fix |
|---|---|---|---|---|---|
| LST-001 | `lib/core/services/local_storage/hive_key_value_store.dart:23` | `DATA-STORAGE` | minor | `read<T>` does `_box.get(key) as T?`, an unchecked cast: a value stored under another type throws a `TypeError` into the caller instead of returning null, and `ThemeCubit.loadSavedTheme` reads without a try, so one drifted value crashes startup | Check the runtime type and return null (logging once) on a mismatch |
| LST-002 | `lib/core/services/local_storage/hive_key_value_store.dart:30`, `:33-35` | `CR-ARCH` | minor | `contains` and `clear` are public members outside the `AppKeyValueStore` contract and have no caller in `lib/` or `test/` | Delete both, or add them to the contract when a consumer needs them |
| LST-003 | `lib/core/services/local_storage/hive_key_value_store.dart:11-15` | `DATA-STORAGE` | minor | `open()` has no failure path: a corrupt or locked box throws out of `setupCoreDependencies`, so the app never starts and no fallback or backup exists | Catch, log, and fall back to an empty box (or recreate the box) so startup survives |
| LST-004 | `test/core/services/local_storage/` (missing file) | `TEST-4` | minor | The only `AppKeyValueStore` implementation has no test; `app_storage_keys_test.dart` pins the key strings but nothing exercises read/write/delete. The class cannot be tested as written either: the constructor is private and `open()` does the I/O | Add a test-visible constructor that takes a `Box` and cover read/write/delete plus the type-mismatch path |
| LST-005 | `lib/core/services/local_storage/app_storage_keys.dart:16`, `:11-13` | `STYLE-KEYS` | nit | Two names no longer match their data: `customAzkar` holds the custom *categories* list (written by `custom_category_local_data_source_impl`), and the `reading*` keys are the tasbeeh/reader settings written by `azkar_tasbeeh_settings_repository_impl` | Keep the values, rename the members to the concepts they hold, and note the rename since the stored values must not change |
| LST-007 | `pubspec.yaml:36` | `DATA-PKG-5` | minor | `hive_flutter` is the project's storage choice but no entry in `docs/decisions.md` records the package, version, reason or the rejected alternative | Add the decision entry `project.md` and the package policy both require |

## Dismissed

| Location | Rule | Why not a violation |
|---|---|---|
| `app_storage_keys.dart:1-2` | `STYLE-NAME` | A constant holder is a plain `class` with a private constructor, the documented tier |
| `app_storage_keys.dart:5-26` | `STYLE-KEYS` | camelCase members with `snake_case` values, all pinned by `app_storage_keys_test.dart`; the two notification keys that live elsewhere are flagged in NTF-010 |
| `app_key_value_store.dart:1` | `STYLE-NAME` | `AppKeyValueStore` is a pure contract declared `abstract interface class`, as the standard requires |
| `app_key_value_store.dart:2`, `:5`, `:8` | `STYLE-COMMENT` | `code-style.md:95` asks for "a short purpose comment above each method" in data and domain, and the three one-line labels are that convention; every sibling contract carries the same (`location_service.dart:5-20`, `location_platform.dart:4-19`, `notification_platform.dart:4-30`, `notification_store.dart:4-7`, `battery_optimization_platform.dart:2-5`). Deleting them would break the documented convention in one file and leave ten others |
| `hive_key_value_store.dart:8` | `STYLE-SIZE` | `Box<dynamic>` is Hive's own type; the store cannot avoid it, and no `dynamic` leaks past the boundary except through `read<T>` (LST-001) |
| `hive_key_value_store.dart:19` | `DATA-STORAGE` | Writes go through the box's own async API, so they are not on the UI isolate's critical path |
| `app_storage_keys_test.dart:6-28` | `TEST-1` | Pinning stored key values is behaviour: renaming a value breaks existing data |

## Notes for the next auditor

- `HiveKeyValueStore` is registered twice in `core/di/app_injector.dart:37-38` (as the concrete type and as `AppKeyValueStore`), and `ThemeCubit` depends on the concrete type (`theme_cubit.dart:16`); the DI shape belongs to `core-foundation`.
- `VersionedListStore` (`lib/features/azkar/data/data_sources/versioned_list_store.dart`) is the layer that implements the `{version, items}` envelope and the one-time unreadable backup; it is tested in `test/features/azkar/data/data_sources/versioned_list_store_test.dart`, not here (`azkar-data-domain`).
- There is no `docs/modules/services/local_storage/`; the gap is tracked in `docs/backlog.md:14`, so it is not listed as a violation.
