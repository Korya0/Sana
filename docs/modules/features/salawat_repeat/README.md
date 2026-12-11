# Salawat repeat

> **Last reviewed:** 2026-12-11
> **Status:** In development

## Purpose & Scope

- **Goal:** a repeating «الصلاة على النبي» reminder that fires with the app closed, in one of four bundled sounds, on an interval the user picks from 15 to 120 minutes.
- **Out of scope:** the other adhkar, the adhan, iOS, custom sounds, any server or account. See `spec.md`.

## Sources of Truth

- `lib/features/salawat_repeat/presentation/cubits/salawat_repeat/salawat_repeat_cubit.dart`
- `lib/features/salawat_repeat/data/repositories/salawat_repeat_repository_impl.dart`
- `lib/features/salawat_repeat/data/data_sources/salawat_repeat_scheduler_data_source_impl.dart`
- `android/app/src/main/kotlin/com/sana/muslim/app/SalawatRepeatScheduler.kt`
- `lib/core/services/notifications/notification_service.dart` (permissions and the 30-slot budget)

## Architecture & Flow

```mermaid
flowchart LR
  V[SalawatRepeatView] --> C[SalawatRepeatCubit]
  C --> R[SalawatRepeatRepository]
  R --> L[SalawatRepeatLocalDataSource]
  R --> S[SalawatRepeatSchedulerDataSource]
  S --> K[SalawatRepeatChannel]
  K --> A[SalawatRepeatScheduler]
  A --> R2[SalawatRepeatReceiver]
  R2 -->|shows| N[Notification channel per sound]
  R2 -->|schedules next| A
  R2 -->|tap opens the screen over Home| V
  B[SalawatRepeatBootReceiver] --> A
  C --> P[NotificationService permissions]
```

The Flutter side owns the settings and the permission flow; the Kotlin side owns the alarms, the notification and the restart after boot. Every change on the Flutter side pushes the full settings to Kotlin, so Kotlin never reads Dart storage.

## State & UI

- One page with three sections: «التذكير» (the switch and the interval stepper grouped in one card), «الصوت» (four sound tiles in one strip), and «فترة التفعيل» (all-day and custom choices, with the custom range's from/to rows inside its card). Every control edits a draft; nothing is stored until «حفظ» (D-013). There is no permission card on the page: turning the switch on with a permission still missing opens a bottom sheet listing every missing permission, and the switch only turns on once they are granted (D-018). Nothing about the notification budget is shown (D-012).
- The page scrolls only when its content is taller than the viewport; widget tests assert that across phone sizes and text scales.
- Dark and light come from the theme tokens; nothing branches on brightness in a widget. The screen carries no brand override, so light shows the app's green primary and dark shows the app's gold (D-009).

## Data & Storage

- Settings live in one key-value entry (`salawat_repeat_settings`) as `{version, enabled, sound, interval_minutes, window, custom_start_minute, custom_end_minute}` (the `salawatRepeat*Key` constants); the two window ends are minutes since midnight, so a window can cross midnight.
- Kotlin keeps its own copy in `SharedPreferences` so a firing alarm never depends on Flutter being alive.
- The chain is one alarm per firing: each alarm schedules the next one before it shows the notification.

## Edge Cases & Limitations

- Missing sound file: the reminder falls back to the device sound, and activation stays on.
- Window end equal to window start is treated as all day.
- The reminder never shows or checks the app-wide budget: it is one reminder on one slot, and the azkar reminders use at most five in seven days, so the ceiling is out of reach in practice (D-012). The core `NotificationBudget` guard is untouched for the features that share it.
- The save confirmation is an immediate notification on the sound's own channel (`SalawatRepeatScheduler.confirm`, id 4102). It takes no scheduled slot: it is not an alarm and never enters the app-wide budget.
- Scrolling is asserted by widget tests: each state scrolls only when its content is taller than the viewport, across phone sizes and text scales; nothing is clipped.
- A custom window crossing midnight is computed from the window start, not from the calendar day.
- Without the exact-alarm permission the native alarm degrades to inexact; the permission sheet shows the exact-alarm card when the user tries to turn the reminder on.
- A failed load fills only the space under the app bar, so its retry button is visible without scrolling at 400x900.
- The preview plays inside the screen and stops when the page closes; its progress ring follows the sound's known duration rather than the playback position. A missing sound file fails the preview with a notice instead of pretending to play.

## Decisions

### D-001: Native Kotlin chain instead of the notification package
- **Decision:** Schedule the repeating reminder with a native `AlarmManager` chain, not with the plugin's repeating schedule.
- **Reason:** The chain must survive the app being killed between firings, and the next alarm has to be armed before the notification is shown. Developer decision on 2026-12-09. [Confirmed]
- **Rejected alternatives:** `flutter_local_notifications` repeats, which cannot re-arm the next firing from native code, and a Dart timer, which dies with the app.
- **Date:** 2026-12-09
- **Status:** Active

### D-002: The settings are pushed to Kotlin on every change
- **Decision:** Flutter owns the settings and pushes a full snapshot to Kotlin; Kotlin never reads the app's key-value store.
- **Reason:** One owner per fact, and a firing alarm needs only `SharedPreferences`.
- **Rejected alternatives:** Kotlin reading the Flutter store (two parsers for one schema), or Flutter scheduling each alarm through the channel (the chain would die with the app).
- **Date:** 2026-12-09
- **Status:** Active

### D-003: Brand gold on this screen in both themes
- **Decision:** This screen keeps the board's gold in light mode too. The light theme's green brand is replaced for this feature's surfaces only, by wrapping the screen and its Home entry in a `Theme` whose `AppColors` extension carries the board's gold.
- **Reason:** The approved board is gold in dark and light; the green light palette would change the selected rows, the stepper and the accent bars.
- **Rejected alternatives:** Following the app's light tokens (the developer asked for the board instead); raw colors inside widgets (the project keeps tokens only).
- **Where:** the selected fill keeps the board gold itself, which is 2.10:1 against a white card: below the 3:1 floor for a boundary, so the state is carried by the check mark (black on gold, 9.99:1), the brand border (3.95:1) and the row's `selected` semantics flag, and not by the fill alone.
- **Where:** `presentation/theme/salawat_repeat_palette.dart` holds the values, `presentation/theme/salawat_repeat_theme.dart` builds the override, and the widgets keep reading `context.color` tokens. Fills keep the board gold (`gold`); rings, hairlines and icons on a light card use `goldUi` (3.95:1 on a white card, 3.65:1 on the light scaffold) and gold text uses `goldText` (6.05:1 on white), because the board gold is 2.10:1 and fails the 3:1 floor for a UI component.
- **Date:** 2026-12-09
- **Status:** Superseded by D-009 (2026-12-09): the developer reversed the light-mode gold, so the override and the palette are gone and light mode follows the app's green.

### D-004: The first reminder comes one interval after the save, or at the window start
- **Decision:** A save arms the chain one interval later when that moment is inside the window; when it is not, the chain arms at the next window start. A resume after the window end arms at the window start, and each firing arms the next one an interval later.
- **Reason:** Developer decision on 2026-12-09: the interval is the time between reminders, so the first one should be a full interval after the user sets it, and a save outside the window should not wait a whole interval after the window opens.
- **Rejected alternatives:** Always arming at the window start (a save at 11:00 with a 30-minute interval would fire at 11:00), or always adding the interval even outside the window (a save at 07:00 would fire at 07:30 with the window closed).
- **Date:** 2026-12-09
- **Status:** Active

### D-005: A save shows a confirmation notification at once
- **Decision:** Every save while the reminder is on shows one notification immediately, on the chosen sound's channel, naming the sound, the interval and the window. It does not enter the notification budget, because it is an immediate `notify` with a fixed id (4102), not a scheduled alarm.
- **Reason:** Developer decision on 2026-12-09: the user should see the reminder works with the sound and settings he just saved instead of waiting an interval to find out.
- **Rejected alternatives:** An in-app toast only (it cannot prove the notification and the sound work); a scheduled one-off alarm (it would take a budget slot and could land outside the window); confirming on a save that turns the reminder off (nothing is left to verify).
- **Date:** 2026-12-09
- **Status:** Active

### D-006: Modern Simplified Fusha copy
- **Decision:** The Arabic copy of this feature is Modern Simplified Fusha with no dialect, following `project.md` rather than the board's Egyptian wording.
- **Reason:** Developer decision on 2026-12-09 (message 84855955): follow the project playbook.
- **Rejected alternatives:** Keeping the board's dialect strings word for word (they matched the board but broke the project rule).
- **Date:** 2026-12-09
- **Status:** Active

### D-007: The permission cards are the app's own state view
- **Decision:** A missing permission shows `AppStateView`'s permission constructors in its `inline` variant, inside the screen card, one permission at a time.
- **Reason:** Developer decision on 2026-12-09 (message 84855955): follow the app's own widget, as `ui.md` requires; the azkar reminders already use the same four constructors.
- **Rejected alternatives:** The hand-built compact card the first draft used (it duplicated a core widget); the `sheet` variant (this screen has no bottom sheets).
- **Where:** the state sliver passes its remaining extent as `fillHeight`, the way `qibla_view` does, so the error state's retry button stays on the first screen instead of falling below the fold (without it `AppStateView` asks for a full screen height inside the sliver and scrolls).
- **Date:** 2026-12-09
- **Status:** Superseded by D-010

### D-008: Opening the screen never moves a reminder that is still coming
- **Decision:** The native side remembers when the pending alarm will fire. A resync (screen opened, app resumed, permission re-check) re-arms that same moment with the same pending intent instead of computing a new one: the call is idempotent, it makes the alarm exact once the exact-alarm permission is granted, and it repairs an alarm the system dropped. A reboot or an app update also re-arms the stored moment while it is still in the future; only a real settings save or a lapsed time computes a new time.
- **Reason:** The screen re-syncs on every open and every resume. Re-arming at `now + interval` there meant a user who opens the app more often than the interval never received a reminder at all, and returning the stored time without arming left the alarm inexact after the permission was granted.
- **Rejected alternatives:** Keeping the time only in Dart (the alarm lives in Kotlin, and a resume after a force stop must still recover), returning the stored time without re-arming (inexact until the next firing, and a dropped alarm stays dropped), or trusting a pending-intent lookup as proof that the alarm is armed (the record outlives a force stop).
- **Date:** 2026-12-09
- **Status:** Active

### D-009: Light mode uses the app's green brand, dark keeps the gold
- **Decision:** This screen and its Home entry carry no brand override. They read the app's own `AppColors`, so light mode shows the app's green primary (`#2E7D32`) and dark mode shows the app's gold (`#D4AF37`). `presentation/theme/salawat_repeat_palette.dart` and `presentation/theme/salawat_repeat_theme.dart` are removed.
- **Reason:** Developer decision on 2026-12-09 (voice note 85229575): the gold primary in light mode was wrong and light mode should use the app's normal green; gold in dark is correct and stays. This reverses D-003.
- **Rejected alternatives:** Keeping the override and copying the app's green into it (a wrapper that would drift from the core palette); keeping the gold in light with a deeper fill (the value was never the problem, the hue was).
- **Where:** every widget already reads `context.color` tokens, so nothing else moved: selected rows, the check mark, the stepper, the accent bars and the sound rows follow the theme in both modes.
- **Date:** 2026-12-09
- **Status:** Active

## Review passes

- Two independent review passes over every line of the feature (2026-12-09). The second one split the sound row into its own widget file, moved the permission cards onto `AppStateView`'s inline variants, took the row's selection mark into `core/widgets/app_selection_mark.dart`, and removed the strings and getters the move left unused.

## Tech Debt

- The four sound files ship as mp3; if the design later asks for ogg, the channel version must be bumped so the new file is picked up.

## Screenshots

Full gallery: [`screenshots/salawat_repeat/`](../../../../screenshots/salawat_repeat/). Every frame exists as a `_light.png` / `_dark.png` pair, captured from `rebuild/develop @ 328805e8`. Duplicate and near-duplicate captures (interval extremes, single-permission sheets, transient toasts) were trimmed to the representative states below.

| State | Light | Dark |
|---|---|---|
| `salawat_settings_off` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_off_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_off_dark.png" width="150"> |
| `salawat_settings_on` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_on_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_on_dark.png" width="150"> |
| `salawat_settings_loading` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_loading_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_loading_dark.png" width="150"> |
| `salawat_settings_error` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_error_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_error_dark.png" width="150"> |
| `salawat_settings_window_custom` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_window_custom_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_window_custom_dark.png" width="150"> |
| `salawat_settings_sound_playing` | <img src="../../../../screenshots/salawat_repeat/salawat_settings_sound_playing_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_settings_sound_playing_dark.png" width="150"> |
| `salawat_permission_sheet` | <img src="../../../../screenshots/salawat_repeat/salawat_permission_sheet_light.png" width="150"> | <img src="../../../../screenshots/salawat_repeat/salawat_permission_sheet_dark.png" width="150"> |

### D-010: A missing permission is one compact line
- **Decision:** A missing permission shows `AppPermissionCard` (core, `core/widgets/states/app_permission_card.dart`): the icon, a title, one line of reason and a small «فتح» button, one permission at a time. The card is built once in core so no screen writes its own version.
- **Reason:** The approved board (`salawat-reminder-ui-final`, frame 9) shows exactly this row, and the `inline` state view it replaces is a tall block that pushed the settings below the fold. Building it in core keeps the single-widget rule that D-007 was protecting.
- **Rejected alternatives:** Keeping the `inline` state view (does not match the board and costs height); a feature-local row (the duplication D-007 rejected).
- **Where:** `SalawatRepeatPermissionSection` maps the four missing-permission states onto it; the button label is `salawatRepeatOpen` («فتح») and the reason lines are `salawatRepeatPermission*`.
- **Date:** 2026-12-09
- **Status:** Superseded by D-018

### D-011: The screen follows the approved board layout
- **Decision:** The screen and its Home entry follow the approved board frame by frame: a centred Home card with the repeat mark, the app bar info button, section titles with the app's accent bar, outlined preview buttons that invert on the selected row, the chosen custom range inside its own row, the interval stepper with a plain plus and minus, and the approved motion (200 ms page lift, 400 ms ring, 220 ms custom rows, 160 ms number and press, 200 ms limit notice).
- **Reason:** Developer decision on 2026-12-09 (voice notes 85281925 and 85282304): the built screen did not match the approved board. Colours stay as D-009 decided.
- **Rejected alternatives:** Filled preview buttons (they read as a different design); a dead info icon (the button opens a three line explanation of what the reminder does).
- **Where:** `SalawatRepeatHomeCard`, `_SalawatRepeatInfoAction`, `AppSectionHeader`, `SalawatRepeatSoundRow`, `SalawatRepeatWindowSection`, `SalawatRepeatIntervalCard`.
- **Limit copy:** the notice keeps the board's short stack and still says why the ceiling exists («خمسة أماكن محفوظة للأذان»), because dropping the reason left the number unexplained.
- **Not changed, and why:** the limit card kept the card surface with a red border instead of the board's red tint, because the theme has no error surface token and this branch does not invent one. (Both the meter and the limit card are gone since D-012.)
- **Date:** 2026-12-09
- **Status:** Superseded by D-017 (layout clauses)

### D-012: The user never sees how many slots are used
- **Decision:** The screen shows no slot meter and no ceiling notice, and the feature does not check the notification budget at all: the switch is always live. `SalawatRepeatSlotsCard`, `SalawatRepeatLimitCard`, the ready state's `usedSlots`/`totalSlots`/`canEnable`, `SalawatRepeatConstants.ownerSlotLimit` and their copy are removed.
- **Reason:** Developer decision on 2026-12-09 (message 85944178): this is one reminder that takes one slot, and the azkar reminders use at most five in seven days, so the ceiling is out of reach in practice and the meter tells the user nothing he can act on.
- **Rejected alternatives:** A meter without the notice (still shows a number that does not matter); keeping the gate with no UI (it would block the switch with no way for the user to understand why).
- **Where:** `NotificationBudget` stays in core for the notification service and the features that share it; this feature sits outside the app-wide budget and no longer reads it.
- **Supersedes:** the meter clause of D-011 and the slot requirements in `spec.md` (lines 17 and 50), which the developer still owns and needs to edit.
- **Date:** 2026-12-09
- **Status:** Active

### D-013: The screen saves only when the user asks
- **Decision:** every control on the screen edits a draft. Nothing reaches the repository until the «حفظ» action in the app bar runs: the switch, the interval, the sound and the window all wait for it. The interval card's range line no longer says «الحفظ تلقائي», and nothing is written when the user leaves.
- **Reason:** developer decision on 2026-12-09 («متفعلش الحفظ التلقائي لا»). He wants the reminder to change when he says so, not while he is still choosing.
- **Rejected alternatives:** Saving on each change (his instruction removes it); a save bar at the bottom of the page (he asked for the app bar); a leave guard that asks to save (not asked for, and it would trap a user who wants to walk away).
- **Where:** `SalawatRepeatCubit` keeps a draft and writes only in `save()`; `SalawatRepeatReady` carries `savedSettings` next to `settings` with `isDirty` and `canSave`; `_SalawatRepeatSaveAction` is the only trigger. The status line reads the saved settings, because those are the ones that run.
- **Supersedes:** the save-on-change clauses of D-005 and `spec.md` lines 15, 43 and 45.
- **Date:** 2026-12-09
- **Status:** Active

### D-014: A «حفظ» word replaces the info button, and it only lights for a valid change
- **Decision:** the app bar's info button and its three-line dialog are gone. A text «حفظ» sits where it was, dead until the draft differs from the saved settings and passes validation. The rules are: the interval stays between 15 and 120 minutes on the 5-minute grid; a custom window needs two different ends, both inside the day; the sound and the switch need no rule because the type already holds them. Permissions are not part of validation: a save is allowed while a permission is missing, and the cards under the switch still say what is missing.
- **Reason:** developer decision on 2026-12-09 («بدل ايقونة انفو اللي في الاب بار اللي ملهاش لازمة ضع مكانها زر نصي حفظ وخلاص ويفعل لما يكون الفالديشن مظبوط»). A custom window with the same minute at both ends would silently become a window around the clock, which is the one state the screen must not save.
- **Rejected alternatives:** Keeping the info dialog behind another entry (he called it useless); enabling the action whenever the screen is open (it would write the same values back).
- **Where:** `SalawatRepeatValidation`, `_SalawatRepeatSaveAction` over `AppTextButton`; `AppStrings.salawatRepeatInfo*` are removed.
- **Date:** 2026-12-09
- **Status:** Active

### D-015: Turning the reminder on offers the permissions in a sheet first
- **Decision:** when the switch goes on and a permission is still missing, a bottom sheet opens with one short line and the app's reminder pattern inside it: `AppStateView`'s inline cards for the notification permission and the battery exemption, each with the button that asks for it. A «متابعة» button closes the sheet. Either answer continues: the switch ends up on, and the same cards stay under it on the screen.
- **Reason:** developer decision on 2026-12-09 («لما المستخدم يفعل التذكير اعرضله دايلوج بسيط او بوتم شيت ... بطلب منه يفتح الاشعارات والبطارية ... وهو لو وافق يكمل»). It is the same sheet pattern the azkar reminder form uses, so the app asks for these permissions one way.
- **Rejected alternatives:** Blocking the switch until both permissions are granted (he said declining does not block); a plain dialog with two buttons (the sheet is the app's reminder pattern).
- **Where:** `SalawatRepeatPermissionSheet` over `AppBottomSheet`, opened from `_SalawatRepeatBody._onToggle`.
- **Date:** 2026-12-09
- **Status:** Superseded by D-018

### D-016: A sound is one tile and one tap, with no durations
- **Decision:** the three sounds sit side by side as tiles: a disc, the sound's name, and nothing else. One tap picks the sound and plays it; a second tap on the playing tile stops it. The playing tile fills its disc and draws a progress ring around it; the chosen tile keeps the brand border and tint. No duration appears anywhere.
- **Reason:** developer decision on 2026-12-09 («مش عاوز الثواني تظظهر اصلا», the v3 board, and the three approved renders). He wanted the length out of the screen and the play action folded into the tile.
- **Rejected alternatives:** Keeping the row's separate play disc (he asked for one tap); showing the duration under the name (he refused the seconds); a list of full-width rows (the approved design is three tiles).
- **Where:** `SalawatRepeatSoundTile` replaces `SalawatRepeatSoundRow`; `SalawatRepeatSoundSection` lays the three out in one row; `AppStrings.salawatRepeatSoundDuration` is removed.
- **Supersedes:** the sound row clauses of D-011 and `spec.md` line 38.
- **Date:** 2026-12-09
- **Status:** Active

### D-017: The screen follows the approved render over the board where they disagree
- **Decision:** the three approved renders and the v3 board win over the board-era layout. The render's measurements win too: window rows are 56 dp tall with 9 dp gaps, the chosen row fills with the render's muted brand `surfaceBrandMuted` (`#7B6620` in dark, `#3C8341` in light, two steps darker per channel than the render's `#3E8742` so the white label clears 4.5:1), the gap from a card to the next section header is 36 dp so the header ink lands at the render's 37.5 dp, a header sits 17 dp above its content, the interval card's gap above the stepper is 12 dp, and the status card's vertical padding is 12 dp so the toggle's 48 dp tap target lands the card at the render's 78 dp. The interval card sits second, right under the enable card, with its own title «تكرار التنبيه (بالدقائق)» and the range paragraph inside it, and one pill holding minus on the right, the value, and plus on the left. The enable card is titled «تفعيل التذكير», not the screen title. The window rows carry a mark only when chosen, with nothing under the «فترة التفعيل» header: a small circle filled with the brand colour and a dark tick inside it, 18 dp across with a 12 dp tick, at the row's far edge, as the render draws it. The interval pill is the render's too: 170 x 38 dp with a hairline border and the sunken surface fill, full-height hairlines 33 dp in from each edge, and 12 dp step glyphs in the brand colour on 48 dp tap boxes that reach 8 dp past the pill so the glyphs land where the render puts them. Section titles in this feature carry no accent bar and read in the brand colour.
- **Reason:** developer decision on 2026-12-09, relayed at 11:32 PM: he approved that exact screen and said apply it, so D-011 is overridden where it disagrees.
- **Rejected alternatives:** keeping the board-era «الفاصل» header, the question line and the round step discs (they are what the render replaces); a feature-local header widget (the accent bar and the title style became optional on `AppSectionHeader` instead, so every other screen is untouched); the white disc with the dark tick that the board drew, which the render replaces with its small brand circle; a 48 dp capsule for the stepper, which the render replaces with its shorter 38 dp pill.
- **Where:** `SalawatRepeatIntervalCard`, `SalawatRepeatStatusCard`, `SalawatRepeatWindowSection`, `SalawatRepeatSettingsSection`, `SalawatRepeatSoundSection`, `AppSectionHeader.showAccent`/`titleStyle`, `AppSelectionMark.tinted`, `AppSize.icon12`, `AppColors.surfaceBrandMuted`.
- **Supersedes:** the layout clauses of D-011, and `spec.md` line 34 (the question line and the «الحفظ تلقائي» range line).
- **Date:** 2026-12-09
- **Status:** Superseded in part by D-019 and D-020 (muted fill and header clauses)

### D-018: The permission sheet gates enabling, with no way past it
- **Decision:** turning the switch on while any permission is still missing opens `SalawatRepeatPermissionBottomSheet`, listing every missing permission (notifications, battery optimisation, exact alarms) as an inline `AppStateView` card with its action. The sheet has no continue button: the switch turns on only once every shown permission is granted, and dismissing the sheet leaves it off. The screen itself shows no permission cards.
- **Reason:** Developer decision (2026-12-10): the reminder must actually work with the app closed, so enabling waits for the grants instead of silently arming a broken chain.
- **Rejected alternatives:** D-015's continue-anyway sheet (it armed a reminder that could never fire); blocking the switch with a plain dialog (the sheet is the app's reminder pattern).
- **Where:** `SalawatRepeatPermissionBottomSheet` over `AppBottomSheet`, opened from the body toggle handler; the sheet pops with `true` only when the last gap closes, and the toggle proceeds only on `true`.
- **Supersedes:** D-010 and D-015.
- **Date:** 2026-12-10
- **Status:** Active

### D-019: The chosen row fills with the primary colour
- **Decision:** `surfaceBrandMuted` is removed from both palettes and the extension. The chosen window row fills with the theme `primary`, and its label uses `textOnPrimary` (white in light, black on the dark gold), keeping the 4.5:1 floor in both themes.
- **Reason:** Developer decision on 2026-12-11: one brand fill token instead of a feature-specific muted derivative of the render colour.
- **Rejected alternatives:** Keeping the muted derivative (a second brand fill to maintain); white fixed text on the dark gold primary (2.10:1, below the floor).
- **Supersedes:** the muted-fill clauses of D-017 and of project-wide D-002.
- **Date:** 2026-12-11
- **Status:** Active

### D-020: Section headers always show the accent bar with one title style
- **Decision:** `AppSectionHeader`'s `showAccent` and `titleStyle` parameters are removed. The accent bar is always shown and every section title uses `font16W700Primary`, in this feature and everywhere else.
- **Reason:** Developer decision on 2026-12-11: section headers must look identical across the app; per-screen header variants were the drift the shared widget exists to prevent.
- **Rejected alternatives:** Keeping the opt-outs for the approved render (the render's header treatment is superseded by the unified app header).
- **Supersedes:** the header clauses of D-017.
- **Date:** 2026-12-11
- **Status:** Active

### D-021: A fourth recitation, and it is the default
- **Decision:** four bundled sounds ship (`salawat_nabi_1`…`salawat_nabi_4`); `salawat_nabi_4` is `SalawatRepeatSound.defaultSound`.
- **Reason:** Developer decision (2026-12-10): the fourth recitation was added to the strip and made the default pick.
- **Rejected alternatives:** Appending it as a non-default extra (the developer picked it as the default).
- **Date:** 2026-12-10
- **Status:** Active
