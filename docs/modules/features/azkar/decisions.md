# Azkar Decisions

> Decision log for the azkar feature. The summary and entry points live in [README.md](README.md).

## Decisions

### D-001: Prefer stored override/custom over bundled azkar per key
- **Decision:** Return azkar from the stored record for the same `categoryKey` when present; otherwise load bundled asset JSON.
- **Reason:** Enables editing built-in categories or adding custom ones without modifying assets, while making restore a simple delete. [Inferred]
- **Rejected alternatives:** Modifying asset files or performing complex runtime merges (more complexity and less safety). [Inferred]
- **Date:** 2026-11-15
- **Status:** Unconfirmed

### D-002: Distinguish custom vs built-in override by key/prefix
- **Decision:** User-created categories use ids prefixed with `custom_`, while built-in overrides are stored under the original built-in key.
- **Reason:** One storage mechanism supports both cases with clear behavior differences (`isCustom`, restore, and display ordering). [Inferred]
- **Rejected alternatives:** Separate storage/models per type (duplication and sync complexity). [Inferred]
- **Date:** 2026-11-15
- **Status:** Unconfirmed

### D-003: Keep built-in category names app-owned
- **Decision:** Keep built-in category titles as defined by the app even when an override exists, and normalize names in listing/management.
- **Reason:** Preserves the official identity of built-in categories while allowing content customization. [Inferred]
- **Rejected alternatives:** Allowing user data to rename built-in categories. [Inferred]
- **Date:** 2026-11-15
- **Status:** Unconfirmed

### D-004: Versioned resilient custom storage (cache + serialized writes + backup)
- **Decision:** Store a versioned envelope (`version/items`) that accepts legacy formats, with in-memory cache, a write queue, and skip/backup handling for corrupted data.
- **Reason:** Provides backward compatibility, better data safety, and fewer lost updates from concurrent writes. [Inferred]
- **Rejected alternatives:** Unversioned raw writes or hard-failing on first corruption (less resilient, higher data-loss risk). [Inferred]
- **Date:** 2026-11-15
- **Status:** Unconfirmed

### D-005: Session-only counter progress with clamped apply-on-edit
- **Decision:** Keep reading counters in memory only, and when applying edits preserve progress by clamping counters to new targets.
- **Reason:** Simplifies persistence while avoiding loss of current-session progress during edits. [Inferred]
- **Rejected alternatives:** Persisting detailed per-zikr progress permanently (added complexity and sync/state cases). [Inferred]
- **Date:** 2026-11-15
- **Status:** Unconfirmed

### D-006: One shared implementation per UI pattern, thin public wrappers
- **Decision:** Keep `CounterRing`, `AppFormSheet`, `AppStateView` (with named constructors `AppStateView.empty`, `AppStateView.error`, `AppStateView.notificationPermission`, etc.), `AppButton` and `VersionedListStore<T>` as the single implementations. Public names (`ZikrCounter`, `TasbeehItemFormBottomSheet`, `AppPrimaryButton`, `AppSecondaryButton`) stay as wrappers so call sites keep their intent. `TasbeehCounter` was dropped: it had no call sites in `lib/` or `test/`, while `ZikrCounter` and `CounterRing` remain. The zikr add/edit flow is a full-screen `ZikrFormView` (D-039), so no `ZikrFormBottomSheet` wrapper exists.
- **Reason:** Removes duplicated logic without touching call sites, which keeps tests and screen code stable.
- **Rejected alternatives:** Rewriting every call site to the new names (wider diff, no behavioural gain).
- **Date:** 2026-11-16
- **Status:** Active

### D-007: `isUserAdded` is the only source of truth for deletability
- **Decision:** Use the explicit `is_user_added` flag alone to decide whether a zikr is deletable (`canBeDeleted => isUserAdded`). `toJson()` always writes the flag; reading defaults to `false` when it is absent. The `id > 100000` heuristic was removed.
- **Reason:** The flag is written for every user-added zikr, so the id-based fallback was redundant and ambiguous; an explicit boolean is accurate and avoids misclassifying a large-id built-in item. [Confirmed]
- **Rejected alternatives:** Keeping the `id > 100000` fallback (ambiguous, can misclassify). [Confirmed]
- **Date:** 2026-11-17
- **Status:** Active

### D-008: Skeleton loading, scoped success, always-on failure feedback
- **Decision:** Full-page/list loading is shown only as a skeleton (target pattern: the custom `ShaderMask` shimmer + `AnimatedSwitcher` state-transition pattern in `.agents/standards/ui.md`); no spinner and no loading toast. Azkar skeletons are not pixel-parity yet — `TasbeehReaderSkeleton` hardcodes a 24 px font size, drops the hint text style, and uses a different structure from `TasbeehLoadedBody`; existing azkar skeletons remain on `Skeletonizer` until migrated. Success toasts are limited to one-shot mutations whose result is not otherwise visible (category save/delete/reset, session completion); copy and counter increments never show one. Every failed user-initiated operation shows an error toast, except a failed full-page load (rendered as `AppStateView.error` with retry) and a failed counter increment (silently reverted because the count change is visible and per-tap toasts would be noisy).
- **Reason:** A skeleton keeps the screen shape stable while data loads; limiting success messages avoids noise on high-frequency or self-evident actions while keeping failures explainable. [Confirmed]
- **Rejected alternatives:** `CircularProgressIndicator` for page loads (layout jump), a success toast for every action (noise, and copy already has system confirmation). [Confirmed]
- **Date:** 2026-11-17
- **Status:** Active

### D-009: Keep azkar management in the app-bar options sheet
- **Status:** Superseded by D-020.

### D-010: Keep home cards still and labels single-line
- **Status:** Superseded by D-018 and D-022.

### D-011: Cap tasbeeh counting at four digits
- **Decision:** Limit target counts and free counting to 9999, and collapse repeated whitespace in saved custom tasbeeh text.
- **Reason:** Keeps counts and custom labels readable and bounded without changing existing azkar target limits.
- **Rejected alternatives:** Three-digit targets or unbounded free counts.
- **Date:** 2026-11-17
- **Status:** Active

### D-012: Keep the home All sheet focused on tasbeeh items
- **Decision:** Hide reading settings from the All sheet opened by the home card, while keeping them in the tasbeeh screen's app-bar sheet.
- **Reason:** The home All action is for choosing and managing tasbeeh; reading settings remain available in their established screen-level options.
- **Rejected alternatives:** Showing reading settings in the home All sheet or removing them from the tasbeeh screen.
- **Note:** D-032 removed the home list-icon "All" button; the saved card still opens the same options sheet from its "تغيير" header action, and the counter screen keeps that sheet too.
- **Date:** 2026-11-17
- **Status:** Active

### D-013: Use the shared All sheet to select a tasbeeh on the counter screen
- **Decision:** The "قائمة السبح" text button at the top of the tasbeeh screen opens the shared `TasbeehOptionsBottomSheet` (create/select/edit/delete) without reading settings; selecting an item switches the current counter in place.
- **Reason:** Reuses one owned sheet for every tasbeeh action and keeps the counter screen's options sheet available for reading settings.
- **Rejected alternatives:** Inline selection list and previous/next controls.
- **Date:** 2026-11-18
- **Status:** Active
- **Note:** The entry point was originally a selected-item control inside the counter; D-038 replaced it with the "قائمة السبح" button.

### D-014: Bound custom tasbeeh text
- **Decision:** Limit custom tasbeeh text to 500 characters (`AppConstants.tasbeehTextMaxLength`).
- **Reason:** Keeps a custom label readable and bounded inside the card.
- **Rejected alternatives:** Allowing unbounded custom text.
- **Date:** 2026-11-18
- **Status:** Active
- **Note:** The original decision also centered the zikr and counter as a group and showed reset as an icon with a label; those parts were superseded by D-034 and D-038, while the 500-character limit still stands.

### D-015: Keep reset beside the tasbeeh selector
- **Status:** Superseded by D-034 and D-038 (the selector and its adjacent reset button no longer exist).

### D-016: Continue counting in a new cycle after the target
- **Decision:** Once a target is reached, the next tap starts the next cycle at one; free counting remains capped at 9999.
- **Reason:** Allows repeated rounds without requiring an explicit reset after every completion.
- **Rejected alternatives:** Ignoring taps after completion.
- **Date:** 2026-11-18
- **Status:** Active

### D-017: Custom-azkar management is the only home options entry
- **Decision:** Remove "إنشاء أذكار" from the home options sheet and keep "إدارة الأذكار" only. The management screen carries its create action in the app bar when the list has items, while the empty state keeps a body button as the only create action.
- **Reason:** The management checklist is the single place for custom azkar, so a second entry duplicated the same destination; placing creation in management keeps it one tap away without duplicating controls.
- **Rejected alternatives:** Keeping both create entries.
- **Note:** Reading settings rows were added back to the home options sheet as shared tiles; they are not a create entry.
- **Date:** 2026-11-18
- **Status:** Active

### D-018: Saved-tasbeeh card drops the remaining line and the marquee
- **Status:** Superseded by D-021 (title now two lines, not one line).

### D-019: Screens declare whether they can go back
- **Decision:** `CommonSliverAppBar.showBack` overrides the implicit navigator check. Shell tab roots that keep an app bar pass `false`; the azkar home has no app bar (see D-020); pushed screens keep the navigator check.
- **Reason:** `Navigator.canPop()` reports the nested navigator's whole stack, not whether this screen has a screen behind it. Inside a shell branch it turns true while a bottom sheet or dialog is open **[Inferred]** (and can keep restored pages), so a tab root could show a back arrow with nowhere to go. It is also a one-time check that does not react to later route changes, so the wrong value can stick after its cause is gone. Declaring the intent per screen is deterministic.
- **Rejected alternatives:** Inferring back visibility solely from `Navigator.canPop()` everywhere.
- **Date:** 2026-11-18
- **Status:** Active

### D-020: Home has no app bar; options live in the section header
- **Decision:** Remove the azkar home app bar and its unused title string, move the options icon to the end of the azkar section header (opposite the "الأذكار" title), and keep the tasbeeh card above the azkar categories. `CommonSliverAppBar` now uses `titleSpacing`/`actionsPadding` aligned to the screen gutter, so the remaining app bars match the content.
- **Reason:** The app bar repeated the section title and spent vertical space on a single action. Keeping the action beside the section it configures makes it visible without an app bar, and the screen now opens on the tasbeeh card. [Confirmed]
- **Rejected alternatives:** Keeping the app bar for the options action, or hiding options behind a category long-press. [Confirmed]
- **Date:** 2026-11-18
- **Status:** Active

### D-021: Tasbeeh home uses a 33-dot ring gauge
- **Decision:** The saved card shows one shared `TasbeehDotRing` (88 px): 33 dots fill in proportion to the count against the target, or against the 999 free-mode ceiling, and the count sits inside the ring. The card title uses up to two lines, and one compact "متابعة التسبيح" primary button sits under the title beside the ring. The empty state uses the same card surface without a ring.
- **Reason:** The ring reads as a rosary and keeps the count inside the same shape, so the saved and empty states share one component instead of two divergent layouts.
- **Rejected alternatives:** The 64 px progress ring, two-line titles inside the arc, or a separate saved/empty layout.
- **Date:** 2026-11-18
- **Status:** Active
- **Note:** Originally a 27-bead arc; the gauge is now a 33-dot ring (`AppConstants.tasbeehDotCount`), and the empty state no longer shows a gauge (D-031).

### D-022: Light motion inside the tasbeeh gauge only
- **Decision:** Motion covers the gauge, the start card, a 200 ms grid fade-in, and the zikr-name cross-fade on the saved card: the empty card's content slides in over 260 ms with the preset chips staggered by 40 ms, the saved count counts up from zero over 600 ms (`easeOutCubic`), the landing dot pops over 220 ms, and the ring and number pulse once when a round completes. The card's actions never animate. Under `context.shouldReduceMotion` the entry slide, preset-chip stagger, count-up, landing-dot pop, completion pulse, and grid fade-in are skipped; only the zikr-name cross-fade and the initial/counting state switch shorten to 120 ms (slides dropped) and still fade. In free mode the displayed count wraps to `0` at 1000 and the ring empties, because its fill recomputes from the wrapped value against the 999 ceiling.
- **Reason:** Motion is limited to data and state changes (the gauge, the start card's entrance, the grid reveal, and the zikr-name swap), so it adds polish without animating the actions, and the count change stays readable.
- **Rejected alternatives:** Animating the card's action buttons, looping motion, or keeping a full free-mode ring at zero.
- **Date:** 2026-11-18
- **Status:** Active

### D-023: Count with an Android-native volume-key bridge
- **Decision:** Intercept volume keys in `MainActivity.dispatchKeyEvent` only while the Dart `VolumeCounterBinding` keeps the native flag enabled, and send one event per physical press over the `sana/volume_buttons` `MethodChannel`. Count the first incomplete reading zikr and the selected tasbeeh item. Mirror tap haptics for volume up; volume down plays one light haptic only on an actual decrement. Show the setting disabled on non-Android platforms.
- **Reason:** Android must consume the key before the system changes device volume, and a small owned bridge avoids a third-party dependency while keeping the enable/disable lifetime explicit. [Confirmed]
- **Rejected alternatives:** Flutter `HardwareKeyboard` (cannot stop the system volume change), third-party volume-button packages (limited iOS support, clone-at-pod-install risk, or unnecessary dependency), and iOS native support for now (deferred to a later platform task).
- **Date:** 2026-11-19
- **Status:** Active
- **Note:** The default was later changed by D-024; all other parts of this decision stand.

### D-024: Enable volume counting by default on Android
- **Decision:** Default `AzkarTasbeehSettingsEntity.volumeButtonCountEnabled` to `true`, so Android users get counting from the first open. A stored `false` from an explicit opt-out still wins, and non-Android platforms keep showing the switch off and disabled.
- **Reason:** The developer wants the feature active immediately on Android rather than requiring users to discover and enable a hidden setting. [Confirmed]
- **Rejected alternatives:** Keeping the original off-by-default behavior.
- **Date:** 2026-11-19
- **Status:** Active

### D-025: Tap decrements, long press resets
- **Status:** Superseded by D-034 (two visible actions instead of hidden gestures).

### D-026: Home gauge counts in place
- **Status:** Superseded by D-032 (gauge is display-only; "متابعة التسبيح" is the only home action).

### D-027: (missing entry)
- **Reason:** Entry absent from the log's history when the numbering gap was found in the 2026-12-12 audit; number retired, no behavior depended on it.
- **Status:** Superseded

### D-028: Start-state gauge is a prompt only, not a control
- **Status:** Superseded by D-031 (the empty state has no gauge or count; it is a header action plus preset chips).

### D-029: One header row controls every bottom sheet
- **Decision:** Put each sheet's title at the start beside a close (`X`) icon, or a back icon when the sheet opens from another sheet. Form sheets move their text Save action to the end of the header, drop the bottom Save/Cancel buttons, and keep Save disabled until the fields are valid.
- **Reason:** The developer wants save and dismiss in one predictable place at the top, matching the edit-azkar screen and the font-size sheet. [Confirmed]
- **Rejected alternatives:** Keeping the bottom Save/Cancel pair, a centered sheet title, or an always-enabled Save.
- **Date:** 2026-11-19
- **Status:** Active

### D-030: Reusable validation at UI, domain and storage boundaries
- **Decision:** `AppValidators` enforces required, minimum Arabic-letter count, character class and duplicate rules; cubits recheck before saving, and storage models sanitize/clamp on read.
- **Reason:** The developer wants no field accepting a one-character or punctuation-only value, and no invalid data entering from sources outside the UI. [Confirmed]
- **Rejected alternatives:** UI-only validation, or per-field ad hoc rules.
- **Date:** 2026-11-19
- **Status:** Active

### D-031: Start card uses a header action and three preset buttons
- **Decision:** The empty tasbeeh card has one header row: the title "السبحة" and, at its end, a brand-colored text button "إنشاء سبحة" with an add icon that opens the custom-tasbeeh sheet. Under the hint "اختر ذكر" sits one bordered 56 px toolbar holding three preset chips — سبحان الله، أستغفر الله، الحمد لله — each showing its label with "33" beneath it.
- **Reason:** The developer wants a short single entry for a custom tasbeeh and a compact set of quick-start actions, without a separate button below the prompt. [Confirmed]
- **Rejected alternatives:** Keeping a hidden number slot, a separate custom button below the prompt, or a filled primary preset button.
- **Date:** 2026-11-19
- **Status:** Active
- **Note:** The original prompt button "السبحة المخصصة" became the header action "إنشاء سبحة", and the three chips moved into one bordered toolbar.

### D-032: Home card keeps one count action
- **Decision:** Remove the list-icon "All" button from the saved-tasbeeh home card, leaving one count action: the "متابعة التسبيح" compact primary button inside the card under the zikr title, beside the dot ring. The header "تغيير" action still opens the tasbeeh options sheet.
- **Reason:** The developer wants fewer controls on the home card and a single clear next action. [Confirmed]
- **Rejected alternatives:** Keeping the All button, or moving the empty-state gauge.
- **Date:** 2026-11-20
- **Status:** Active
- **Note:** The button fills the column beside the ring rather than being centered on its own; the empty state is untouched.

### D-033: (missing entry)
- **Reason:** Entry absent from the log's history when the numbering gap was found in the 2026-12-12 audit; number retired, no behavior depended on it.
- **Status:** Superseded

### D-034: Visible two-part count adjust control
- **Decision:** Replace the single reset icon in both reading and tasbeeh cards with a shared control: minus = decrement one, refresh with a `0` badge = full reset.
- **Reason:** The developer wants each action visible and self-explanatory instead of a hidden tap/long-press difference. [Confirmed]
- **Rejected alternatives:** One icon with two gestures, or a dialog.
- **Date:** 2026-11-20
- **Status:** Active

### D-035: Reminder form sheet — unified UX patterns
- **Decision:** The azkar reminder form sheet (`azkar_reminder_form_bottom_sheet.dart`) uses: (a) `AppTimePicker.show(context, initialTime: _time)` for time selection — never raw `showTimePicker()`; (b) one row with three sections: a centered, unboxed clock icon, a start-aligned column containing the time label and selected time, and the time picker action; (c) all seven weekdays are selected by default for a new reminder, while editing retains the saved selection; (d) Save stays in the header and is enabled only when the time and at least one weekday are valid and differ from the values initially loaded; (e) Delete follows Save in the header, is red (`font14W700Error`), and is enabled only when a reminder already exists for the category (`hasExisting`); (f) weekday chips wrap into four in the first row and three centered in the second, ordered Saturday-first (Islamic week: 6,7,1,2,3,4,5); (g) `AppStateView` named constructors (`notificationPermission`, `notificationDenied`, `error`) with `AppStateVariant.sheet` for all permission/denied/error states, rendered directly on the sheet below its header without an extra card.
- **Reason:** The two-row weekday layout follows the developer-provided design while keeping all seven day choices visible; the shared permission widget keeps states consistent. [Confirmed]
- **Rejected alternatives:** Horizontal scrolling for weekdays; bottom Save/Cancel buttons; a separate permission screen.
- **Date:** 2026-12-05
- **Status:** Unconfirmed
- **Note:** Widget tests pass, awaiting visual verification.

### D-036: Reminder eligibility — 4 daily built-ins + all custom categories (max 5 total)
- **Decision:** Restrict azkar reminders to custom categories (`custom_*`) and the four built-in daily categories (`morning`, `evening`, `waking_up`, `sleep`), enforced via `AzkarReminderConstants.isCategoryEligible(categoryId)` in both `AzkarCategoryActionsBottomSheet` (UI) and `AzkarRemindersCubit.save` (cubit guard). The total cap remains `maxCategoriesWithReminder = 5` across any mix of eligible categories.
- **Reason:** Other built-in categories (e.g. restroom, clothes, travel) are situational rather than daily scheduled routines; limiting reminders to the four daily categories plus user-created custom categories keeps the options sheet clean while letting the user freely allocate all 5 reminder slots. [Confirmed]
- **Rejected alternatives:** Showing the reminder option on all 23 built-in categories.
- **Date:** 2026-11-29
- **Status:** Active

### D-037: Keep reader and tasbeeh settings inline with contextual actions
- **Decision:** Show haptic feedback, volume-button counting, and font-size controls together in the azkar home options sheet and tasbeeh app-bar sheet. On the azkar reading screen, one three-dot action opens the category-actions sheet with the same settings section above the category actions.
- **Reason:** The user wants settings immediately available without navigating to a separate font-size sheet, while keeping category-specific actions together in the reader. [Confirmed]
- **Rejected alternatives:** Keeping separate app-bar sheets for settings and category actions.
- **Note:** Long-press category actions on the home screen are unchanged.
- **Date:** 2026-12-05
- **Status:** Unconfirmed
- **Note:** Unit and widget tests pass, awaiting visual verification.

### D-038: Tasbeeh screen reuses the shared start and reading cards
- **Decision:** Use the home tasbeeh card unchanged for the tasbeeh screen's empty state, titled "السبحة" with the hint "اختر ذكر", three preset chips, and the create action. In the loaded state, use the same reading-card surface as the azkar reader, with copy, an outlined counter/decrement/reset pill, and icon-only edit/delete actions inside the card. Keep the create and list actions. The tasbeeh item has no virtue field, so no virtue section is shown. The screen does not scroll; long text scrolls inside the card.
- **Reason:** The developer wants the tasbeeh screen to follow the home start card and azkar reading experience while retaining its current item-management entry points.
- **Supersedes:** The tasbeeh screen's standalone preset-grid start state and menu-based counter adjustments. D-031's label is shortened from "السبحة المخصصة" to "السبحة".
- **Date:** 2026-12-05
- **Status:** Unconfirmed
- **Note:** Unit and widget tests pass, awaiting visual verification.

### D-039: Use a full-screen form for adding or editing a zikr
- **Decision:** Open the zikr text, optional virtue, and target-count form as a dedicated full-screen view from the custom-category editor. Saving returns to the editor and keeps its unsaved category draft.
- **Reason:** The multi-field form includes long text inputs, so a full page provides more room while preserving the editing context.
- **Rejected alternatives:** Keeping the zikr form in a bottom sheet.
- **Date:** 2026-12-05
- **Status:** Unconfirmed
- **Note:** Widget tests pass, awaiting visual verification.

