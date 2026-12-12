# Azkar

> **Last reviewed:** 2026-12-08
> **Status:** In development

## Purpose & Scope
- **Goal:** Let users browse built-in azkar categories, read and count zikr in a reader, adjust reading font size, count with the hardware volume buttons on Android, and create/manage custom categories or overrides of built-in ones.
- **Out of scope:** No cloud sync or accounts. Reader zikr counters are in-memory per session; tasbeeh counts and targets are saved locally. Volume-button counting is Android-only for now; on other platforms the setting is visible but disabled, and iPhone support is deferred.

## Sources of Truth
- `lib/features/azkar/presentation/cubits/azkar/azkar_cubit.dart`
- `lib/features/azkar/presentation/cubits/categories/azkar_categories_cubit.dart`
- `lib/features/azkar/presentation/cubits/custom_azkar/custom_azkar_cubit.dart`
- `lib/features/azkar/presentation/cubits/tasbeeh/tasbeeh_cubit.dart`
- `lib/features/azkar/presentation/cubits/azkar_tasbeeh_settings/azkar_tasbeeh_settings_cubit.dart`
- `lib/features/azkar/presentation/cubits/reminders/azkar_reminders_cubit.dart`

## Glossary
| Term | Meaning |
|---|---|
| Category (تصنيف/قسم) | An azkar collection. `AzkarCategoryEntity` (`key`, `title`, `cardTitle`, `isCustom`, `isModified`). |
| Zikr (ذكر) | A single item with target `count`. `ZikrEntity` (`id`, `text`, `count`, `description?`, `isUserAdded`). `canBeDeleted => isUserAdded`. |
| Custom category | User-created category stored with id prefixed `custom_` (`customCategoryIdPrefix`). |
| Override | Modified built-in category saved under the original built-in key (no `custom_` prefix) in custom storage; shown as `isModified`. |
| Restore | Delete the stored override/custom record so reading falls back to bundled original. |

## Architecture & Flow
```mermaid
flowchart TB
  subgraph Presentation
    V[Views/Widgets] --> C[Cubits: Categories, Azkar, CustomAzkar,\nTasbeeh, AzkarTasbeehSettings, Reminders]
  end
  subgraph Domain
    C --> UC[Use Cases] --> IR[Repository Interfaces]
  end
  subgraph Data
    IR --> RImpl[Repository Impl]
    RImpl --> ADS[AzkarLocalDataSourceImpl\nbundled assets/json/azkar/*]
    RImpl --> CDS[CustomCategoryLocalDataSourceImpl\nKeyValueStore: custom_azkar, custom_azkar_unreadable]
    RImpl --> TDS[TasbeehLocalDataSourceImpl\nKeyValueStore: tasbeeh_items, tasbeeh_items_unreadable]
    RImpl --> RS[AzkarTasbeehSettingsRepositoryImpl\nKeyValueStore: reading_font_size,\nreading_haptic_feedback, reading_volume_button_count]
    RImpl --> ARDS[AzkarReminderLocalDataSourceImpl\nKeyValueStore: azkar_reminders]
  end
  C --> NS[NotificationService\ncore/services/notifications]
```

`AzkarRepositoryImpl.getZikrsByCategory` resolves content by key:

- If a stored custom/override record exists for the key, return it.
- Otherwise, load bundled asset JSON.

## State & UI (only if non-obvious)
- **Categories:** `AzkarCategoriesCubit` merges built-in + custom, marks built-ins `isModified` when an override exists for the same key, and lists custom (`custom_`) first.
- **Reader completion/exit:** auto-close triggers only when the session becomes fully completed with the same azkar list instance — not when edits make it appear complete. Exit confirms only if progress started and not all items completed.
- **Volume buttons (Android):** `VolumeCounterBinding` attaches only while the setting is on, a counter is ready, the route is current, and the app is resumed. `MainActivity.dispatchKeyEvent` consumes keys and sends one event per physical press (`repeatCount == 0`). Reader counts the first incomplete zikr; tasbeeh counts the selected item. Volume down stops at zero. Guards and press handling are detailed under Edge Cases.
- **Home gauge:** display-only — no tap counting, no fingerprint cue. The "متابعة التسبيح" button beside the 33-dot ring opens the counter screen. (D-032)
- **Tasbeeh cycling:** reaching a target starts a new cycle at one on the next tap; free counting caps at 9999. The home dot gauge displays free counts with a hard reset to zero at 1000 (`tasbeehFreeModeCount`), fill ceiling 999.
- **Reading settings:** a save failure emits `Error` carrying the persisted settings for untouched fields, so the UI can revert and show a toast. (`azkar_tasbeeh_settings_cubit.dart`, `widgets/common/font_size_section.dart`)
- **Settings sheets:** the home azkar options sheet, tasbeeh app-bar sheet, and reading-screen options sheet share one inline settings section for haptics, volume-button counting, and font size. The reading screen's three-dot action keeps category actions in the same sheet. Home category long-press actions remain separate and unchanged.
- **Feedback:** skeleton loading covers full-page loads and the two home blocks (`TasbeehInitialSkeleton`/`TasbeehCountingSkeleton` for the tasbeeh card, `AzkarCategoriesSkeleton` for the categories section); no spinner anywhere. Success toasts for one-shot mutations whose result is not otherwise visible (category save/delete/reset, session completion). Every failed user-initiated operation shows an error toast; failed counter increments revert silently. (D-008)
- **Counters:** `CounterRing` drives both zikr and tasbeeh counters. Null target = count freely to 9999; non-null target shows remaining and completes on reaching it. The tasbeeh counter writes optimistically and reverts only the affected item when the save fails (`TasbeehCubit`); reader counters are in-memory.
- **Form fields:** `AppTextAreaField` fixed-height box (`minHeight ?? AppSize.h75`), scrolls internally — never grows with content. Character counters use `text.characters.length` matching the enforced formatter limit. Every target-count field shares `AppConstants.targetCountMaxDigits = 4`.
- **Routes:** reader `/azkar/:categoryKey`, tasbeeh `/tasbeeh`, custom form `/custom-zikr-form`, zikr form `/zikr-form`, manage list `/custom-azkar-list`, azkar tab in shell. (`app_routes.dart`, `azkar_tasbeeh_router.dart`)
- **Reminders:** `AzkarRemindersCubit` integrates with the shared `NotificationService` (`core/services/notifications/`) and `AzkarReminderRepository`. Only custom categories (`custom_*`) and four built-in daily categories (`morning`, `evening`, `waking_up`, `sleep`) are eligible (`AzkarReminderConstants.isCategoryEligible`), with a total cap of `5` categories (`maxCategoriesWithReminder`). Deleting a custom category cancels and removes its reminder via `AzkarReminderCleaner`; restoring a built-in category keeps it because the category still exists. Notification taps route to the category reader via `AzkarNotificationNavigation`.
- **Reminder consistency:** save persists the reminder record before scheduling its notification; if scheduling fails the previous reminder is restored and rescheduled, or the new record and its notification are both dropped. Delete removes the record before cancelling the notification. A repository failure therefore leaves the schedule untouched, never a listed reminder without one. An existing reminder can be deleted from the permission/denied sheet even while permission is denied.
- **Delivery guidance:** after notification permission is granted, the reminder sheet also shows the shared battery-optimization and exact-alarm state views when the system reports them as missing (`isIgnoringBatteryOptimizations()` false, `canScheduleExact()` false on Android). Their actions request the exemption/alarm permission and recheck; a check failure is shown as an error state instead of being ignored.

## Data & Storage
- **Bundled source:** `assets/json/azkar/categories.json` and `assets/json/azkar/<key>.json` via `AzkarLocalDataSourceImpl`.
- **Custom/overrides store** (`AppStorageKeys.customCategories`, `CustomCategoryLocalDataSourceImpl`): versioned JSON envelope `{ "version": 1, "items": [...] }`; reads accept legacy list or missing version; uses in-memory cache and a serialized write queue; skips corrupted items (with logging) and best-effort backs up unreadable raw payload to `custom_azkar_unreadable` (not overwritten if present). The envelope, cache, write queue and backup logic live once in `VersionedListStore<T>` (`data_sources/versioned_list_store.dart`); each data source supplies keys and JSON mapping.
- **Reading settings:** `AppStorageKeys.tasbeehReaderFontSize` (`reading_font_size`, `double`, default 20, clamped 14–32), `AppStorageKeys.tasbeehReaderHapticFeedback` (`reading_haptic_feedback`, `bool`, default true), and `AppStorageKeys.tasbeehReaderVolumeButtonCount` (`reading_volume_button_count`, `bool`, default true on first open) in `azkar_tasbeeh_settings_repository_impl.dart` / `azkar_tasbeeh_settings_entity.dart`.
- **Tasbeeh items:** `AppStorageKeys.tasbeehItems` stores each item's text, count, optional target, and last-used time in the same `VersionedListStore` envelope (`TasbeehLocalDataSourceImpl`). On read, a target outside 1–9999 is dropped to `null`, the count is clamped to 0–9999, and a missing/invalid timestamp falls back to a fixed epoch (`DateTime.fromMillisecondsSinceEpoch(0)`) so ordering is deterministic (`tasbeeh_item_model.dart`).
- **Reminder records:** `AppStorageKeys.azkarReminders` is a plain JSON list (not the versioned envelope) written with snake_case keys; reads still accept the legacy camelCase keys, and weekdays are saved sorted (`azkar_reminder_local_data_source_impl.dart`, `azkar_reminder_constants.dart`).
- **IDs/rules:** custom category ids prefixed `custom_`, classified through the `isCustomCategoryId` extension (`domain/extensions/custom_category_id_extension.dart`). Zikr `is_user_added` is the single source of truth for user-added items: written explicitly by `toJson()` (true or false), read back with a `false` default when absent; `canBeDeleted => isUserAdded`. Bundled and stored zikr are sanitized on read: text whitespace collapsed, count clamped to 1–9999, and a missing id becomes a unique negative fallback derived from the item's list index (`-1 - index`) so counters of malformed items never collide. (`azkar_constants.dart`, `zikr_model.dart`, `zikr_entity.dart`)

## Edge Cases & Limitations
- **Corrupt/unexpected custom storage:** falls back to an empty usable state while preserving unreadable raw backup; partially corrupt items are skipped to avoid silent data loss on later writes. A stored schema version newer than the app understands is read best-effort with a warning instead of being rejected. (`versioned_list_store.dart`)
- **Legacy `is_user_added` absence:** custom storage written before `toJson()` emitted the flag reads those zikr as not user-added (not deletable). No migration added — app not yet in production and `schemaVersion` is unchanged.
- **Concurrent writes:** serialized via a write queue to prevent lost updates.
- **Duplicate/late actions:** submit/exit/dialog guards, `PopScope(canPop: false)` in reader, and `isClosed` checks after async work to avoid duplicate handling or emits after dispose.
- **Load/save/delete failures:** mapped to `CacheFailure` with user-facing messages (`AppStrings.azkarLoadError/azkarSaveError/azkarDeleteError`); UI shows error/toast and allows retry; a failed save keeps the form open.
- **Built-in edit constraints:** built-in name locked and non-deletable original items limited to target-count edits; user-added/deletable items are editable/removable. (`custom_azkar_form_view.dart`)
- **Deep link without title extra:** title resolved from built-in categories or the stored custom record as fallback. (`azkar_cubit.dart`)
- **Reader selection:** the selected index snaps to the first incomplete zikr when the selected one completes or the list changes, so a completed card is not left selected. (`AzkarLoaded.normalizedSelection`)
- **Reader auto-close:** the completion toast is shown immediately, but the screen closes only after a 500 ms timer and only if the reader route is still current; if a sheet covered the route when the timer fired, the reader stays open and does not retry. (`zikr_list_view.dart`)
- **Volume-button guards:** interception is disabled when the setting is off, when no counter is ready (reader fully completed or no selected tasbeeh), when another route covers the screen, when the app is not resumed, and when a settings sheet is open. The native side also stops intercepting in `onPause`. (`volume_counter_binding.dart`, `MainActivity.kt`)
- **Volume-button press handling:** one count per physical press; key auto-repeat and key-up are consumed while interception is active, so holding a button does not add or remove multiple counts. Volume down on a zero count does nothing and plays no haptic. (`MainActivity.kt`, `haptic_feedback.dart`)
- **Limitation:** counter progress is session-only (not persisted).
- **No scrolling on fitting state screens:** error/empty states in tasbeeh, custom list and zikr list pass `SliverLayoutBuilder.remainingPaintExtent` as `AppStateView.error`/`AppStateView.empty` `fillHeight`; the home-section states use `AppStateVariant.inline` because they are content-sized inside a card. Previously the full-screen `minHeight` made these screens scroll by 56–352px (`.agents/standards/ui.md`).
- **Loading skeleton:** `ZikrListSkeleton` is `Skeletonizer.sliver` over `SliverFillRemaining(hasScrollBody: false)` holding a dummy header and zikr card; it fills the remaining sliver height rather than using a fixed height.

## Decisions

All decisions for this feature live in [decisions.md](decisions.md).

## Screenshots

Full gallery: [`screenshots/azkar/`](../../../../screenshots/azkar/). Every frame exists as a `_light.png` / `_dark.png` pair, captured from `rebuild/develop @ 78475faa`.

### Azkar home
| State | Light | Dark |
|---|---|---|
| `azkar_home_default` | <img src="../../../../screenshots/azkar/azkar_home_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_home_default_dark.png" width="150"> |
| `azkar_home_loading` | <img src="../../../../screenshots/azkar/azkar_home_loading_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_home_loading_dark.png" width="150"> |
| `azkar_home_error` | <img src="../../../../screenshots/azkar/azkar_home_error_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_home_error_dark.png" width="150"> |
| `azkar_home_custom_category_card` | <img src="../../../../screenshots/azkar/azkar_home_custom_category_card_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_home_custom_category_card_dark.png" width="150"> |
| `azkar_home_tasbeeh_card_loaded` | <img src="../../../../screenshots/azkar/azkar_home_tasbeeh_card_loaded_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_home_tasbeeh_card_loaded_dark.png" width="150"> |
| `home_options_sheet_default` | <img src="../../../../screenshots/azkar/home_options_sheet_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/home_options_sheet_default_dark.png" width="150"> |

### Zikr list
| State | Light | Dark |
|---|---|---|
| `zikr_list_in_progress` | <img src="../../../../screenshots/azkar/zikr_list_in_progress_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_list_in_progress_dark.png" width="150"> |
| `zikr_list_all_completed` | <img src="../../../../screenshots/azkar/zikr_list_all_completed_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_list_all_completed_dark.png" width="150"> |
| `zikr_list_loading` | <img src="../../../../screenshots/azkar/zikr_list_loading_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_list_loading_dark.png" width="150"> |
| `zikr_list_error` | <img src="../../../../screenshots/azkar/zikr_list_error_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_list_error_dark.png" width="150"> |
| `zikr_list_reading_mode` | <img src="../../../../screenshots/azkar/zikr_list_reading_mode_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_list_reading_mode_dark.png" width="150"> |
| `custom_category_reading` | <img src="../../../../screenshots/azkar/custom_category_reading_light.png" width="150"> | <img src="../../../../screenshots/azkar/custom_category_reading_dark.png" width="150"> |
| `category_actions_sheet_builtin` | <img src="../../../../screenshots/azkar/category_actions_sheet_builtin_light.png" width="150"> | <img src="../../../../screenshots/azkar/category_actions_sheet_builtin_dark.png" width="150"> |
| `custom_zikr_actions_sheet` | <img src="../../../../screenshots/azkar/custom_zikr_actions_sheet_light.png" width="150"> | <img src="../../../../screenshots/azkar/custom_zikr_actions_sheet_dark.png" width="150"> |
| `builtin_category_edit_screen` | <img src="../../../../screenshots/azkar/builtin_category_edit_screen_light.png" width="150"> | <img src="../../../../screenshots/azkar/builtin_category_edit_screen_dark.png" width="150"> |

### Forms & dialogs
| State | Light | Dark |
|---|---|---|
| `zikr_form_add` | <img src="../../../../screenshots/azkar/zikr_form_add_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_form_add_dark.png" width="150"> |
| `zikr_form_filled` | <img src="../../../../screenshots/azkar/zikr_form_filled_light.png" width="150"> | <img src="../../../../screenshots/azkar/zikr_form_filled_dark.png" width="150"> |
| `custom_azkar_form_create_empty` | <img src="../../../../screenshots/azkar/custom_azkar_form_create_empty_light.png" width="150"> | <img src="../../../../screenshots/azkar/custom_azkar_form_create_empty_dark.png" width="150"> |
| `custom_azkar_list_empty` | <img src="../../../../screenshots/azkar/custom_azkar_list_empty_light.png" width="150"> | <img src="../../../../screenshots/azkar/custom_azkar_list_empty_dark.png" width="150"> |
| `custom_azkar_list_with_items` | <img src="../../../../screenshots/azkar/custom_azkar_list_with_items_light.png" width="150"> | <img src="../../../../screenshots/azkar/custom_azkar_list_with_items_dark.png" width="150"> |
| `delete_category_dialog` | <img src="../../../../screenshots/azkar/delete_category_dialog_light.png" width="150"> | <img src="../../../../screenshots/azkar/delete_category_dialog_dark.png" width="150"> |
| `exit_confirmation_dialog_unsaved_progress` | <img src="../../../../screenshots/azkar/exit_confirmation_dialog_unsaved_progress_light.png" width="150"> | <img src="../../../../screenshots/azkar/exit_confirmation_dialog_unsaved_progress_dark.png" width="150"> |

### Reminder
| State | Light | Dark |
|---|---|---|
| `reminder_form_sheet_default` | <img src="../../../../screenshots/azkar/reminder_form_sheet_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/reminder_form_sheet_default_dark.png" width="150"> |
| `reminder_sheet_battery_optimization` | <img src="../../../../screenshots/azkar/reminder_sheet_battery_optimization_light.png" width="150"> | <img src="../../../../screenshots/azkar/reminder_sheet_battery_optimization_dark.png" width="150"> |

### Tasbeeh
| State | Light | Dark |
|---|---|---|
| `tasbeeh_default` | <img src="../../../../screenshots/azkar/tasbeeh_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/tasbeeh_default_dark.png" width="150"> |
| `tasbeeh_progress` | <img src="../../../../screenshots/azkar/tasbeeh_progress_light.png" width="150"> | <img src="../../../../screenshots/azkar/tasbeeh_progress_dark.png" width="150"> |
| `tasbeeh_form_sheet_create` | <img src="../../../../screenshots/azkar/tasbeeh_form_sheet_create_light.png" width="150"> | <img src="../../../../screenshots/azkar/tasbeeh_form_sheet_create_dark.png" width="150"> |
| `tasbeeh_form_sheet_edit` | <img src="../../../../screenshots/azkar/tasbeeh_form_sheet_edit_light.png" width="150"> | <img src="../../../../screenshots/azkar/tasbeeh_form_sheet_edit_dark.png" width="150"> |
| `tasbeeh_list_sheet_default` | <img src="../../../../screenshots/azkar/tasbeeh_list_sheet_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/tasbeeh_list_sheet_default_dark.png" width="150"> |
| `reading_settings_sheet_default` | <img src="../../../../screenshots/azkar/reading_settings_sheet_default_light.png" width="150"> | <img src="../../../../screenshots/azkar/reading_settings_sheet_default_dark.png" width="150"> |
| `delete_tasbeeh_dialog_confirm` | <img src="../../../../screenshots/azkar/delete_tasbeeh_dialog_confirm_light.png" width="150"> | <img src="../../../../screenshots/azkar/delete_tasbeeh_dialog_confirm_dark.png" width="150"> |

### Help
| State | Light | Dark |
|---|---|---|
| `azkar_help_dialog_page1` | <img src="../../../../screenshots/azkar/azkar_help_dialog_page1_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_help_dialog_page1_dark.png" width="150"> |
| `azkar_help_dialog_page2` | <img src="../../../../screenshots/azkar/azkar_help_dialog_page2_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_help_dialog_page2_dark.png" width="150"> |
| `azkar_help_dialog_page3` | <img src="../../../../screenshots/azkar/azkar_help_dialog_page3_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_help_dialog_page3_dark.png" width="150"> |
| `azkar_help_dialog_page4` | <img src="../../../../screenshots/azkar/azkar_help_dialog_page4_light.png" width="150"> | <img src="../../../../screenshots/azkar/azkar_help_dialog_page4_dark.png" width="150"> |

Not captured yet (Android device needed): `edit_target_count_sheet`, `home_options_sheet_volume_button_enabled`, `reminder_sheet_exact_alarm`, `reminder_sheet_permission_required`, `reminder_sheet_permission_denied`, `tasbeeh_error` (plus `azkar_home_tasbeeh_card_error` if the card strip differs). App-icon switching is a service behavior, not a screen.
