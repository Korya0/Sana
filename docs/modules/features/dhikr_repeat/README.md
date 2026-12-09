# Dhikr repeat

> **Last reviewed:** 2026-12-09
> **Status:** In development

## Purpose & Scope

- **Goal:** a repeating «الصلاة على النبي» reminder that fires with the app closed, in one of three bundled sounds, on an interval the user picks from 15 to 120 minutes.
- **Out of scope:** the other adhkar, the adhan, iOS, custom sounds, any server or account. See `spec.md`.

## Sources of Truth

- `lib/features/dhikr_repeat/presentation/cubits/dhikr_repeat/dhikr_repeat_cubit.dart`
- `lib/features/dhikr_repeat/data/repositories/dhikr_repeat_repository_impl.dart`
- `lib/features/dhikr_repeat/data/data_sources/dhikr_repeat_scheduler_data_source_impl.dart`
- `android/app/src/main/kotlin/com/sana/muslim/app/DhikrRepeatScheduler.kt`
- `lib/core/services/notifications/notification_service.dart` (permissions and the 30-slot budget)

## Architecture & Flow

```mermaid
flowchart LR
  V[DhikrRepeatView] --> C[DhikrRepeatCubit]
  C --> R[DhikrRepeatRepository]
  R --> L[DhikrRepeatLocalDataSource]
  R --> S[DhikrRepeatSchedulerDataSource]
  S --> K[DhikrRepeatChannel]
  K --> A[DhikrRepeatScheduler]
  A --> R2[DhikrRepeatReceiver]
  R2 -->|shows| N[Notification channel per sound]
  R2 -->|schedules next| A
  B[DhikrRepeatBootReceiver] --> A
  C --> P[NotificationService permissions]
```

The Flutter side owns the settings and the permission flow; the Kotlin side owns the alarms, the notification and the restart after boot. Every change on the Flutter side pushes the full settings to Kotlin, so Kotlin never reads Dart storage.

## State & UI

- One page, no bottom sheet: slot card, switch card, sound rows, interval card, window rows, and a compact permission card when something is missing.
- The page fits one phone screen without scrolling; the interval and window rows are the parts that grow.
- Dark and light come from the theme tokens; nothing branches on brightness in a widget.

## Data & Storage

- Settings live in one key-value entry (`dhikr_repeat_settings`) as `{version, enabled, sound, interval, window, custom_start, custom_end}`; minutes are stored as minutes since midnight, so a window can cross midnight.
- Kotlin keeps its own copy in `SharedPreferences` so a firing alarm never depends on Flutter being alive.
- The chain is one alarm per firing: each alarm schedules the next one before it shows the notification.

## Edge Cases & Limitations

- Missing sound file: the reminder falls back to the device sound, and activation stays on.
- Window end equal to window start is treated as all day.
- At 30 stored notifications the switch cannot be enabled; the notice names the reason and how to free a slot.
- A custom window crossing midnight is computed from the window start, not from the calendar day.
- Without the exact-alarm permission the alarm is inexact and the screen shows the delay warning.
- The preview plays inside the screen and stops when the page closes.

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

## Tech Debt

- The three sound files ship as mp3; if the design later asks for ogg, the channel version must be bumped so the new file is picked up.

## Screenshots

The developer captures them under `screenshots/dhikr_repeat/` once the screen is verified in the app.

## D-003: brand gold on this screen in both themes

- **Decision:** this screen keeps the board's gold in light mode too. The
  light theme's green brand is replaced for this feature's surfaces only, by
  wrapping the screen and its Home entry in a `Theme` whose `AppColors`
  extension carries the board's gold.
- **Reason:** the approved board is gold in dark and light; the green light
  palette would change the selected rows, the stepper and the accent bars.
- **Rejected:** following the app's light tokens (the reviewer asked for the
  board instead); raw colors inside widgets (the project keeps tokens only).
- **Where:** `presentation/theme/dhikr_repeat_palette.dart` holds the values,
  `presentation/theme/dhikr_repeat_theme.dart` builds the override, and the
  widgets keep reading `context.color` tokens as usual. Gold text on a light
  card is deepened to `goldText` so it still passes the contrast guideline.
- **Date:** 2026-12-09
- **Status:** active
