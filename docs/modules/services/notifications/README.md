# Notifications

> **Last reviewed:** 2026-12-07
> **Status:** In development
> **Approved:** Earlier device confirmation on 2026-11-29 (`SM A226B`); the developer reset the status to In development on 2026-12-07.

## Purpose & Scope

- **Goal:** Pending confirmation in `spec.md` (two proposed phrasings wait in its Open Questions).
- **Out of scope:** Custom notification sounds, remote push notifications and streak notifications. The phone's default sound is used for every notification, except the one reminder covered by D-008 (Salawat repeat ships four bundled sounds, `salawat_nabi_1` to `salawat_nabi_4`, with `salawat_nabi_4` as the default).

## Sources of Truth

- `lib/core/services/notifications/notification_service.dart`
- `lib/core/services/notifications/local_notification_platform.dart`
- `lib/core/services/notifications/key_value_notification_store.dart`
- `lib/core/services/notifications/notification_navigation.dart`
- `lib/core/services/notifications/notification_budget.dart`
- `lib/core/services/notifications/battery_optimization_platform.dart`

## Architecture & Flow

```mermaid
flowchart LR
  F[Consuming feature] --> S[NotificationService]
  S --> P[NotificationPlatform]
  S --> St[NotificationStore]
  P --> L[flutter_local_notifications]
  St --> KV[AppKeyValueStore]
  L --> N[System notification]
  N -->|tap| Nav[NotificationNavigation]
  Nav --> H[Feature handler]
```

`NotificationService` is the only entry point consumers use. `LocalNotificationPlatform` wraps `flutter_local_notifications` and `permission_handler`; `PermissionHandlerBatteryOptimizationPlatform` wraps the battery-optimization permission; `KeyValueNotificationStore` persists the active reminders in the app key-value store.

## Guidelines for consuming features

- The Quran and Azkar features must follow `spec.md` instead of defining their own notification rules.
- Ask for notification and exact alarm permissions with the same check → explanation → request → denied-with-settings flow used by the Qibla location permission.
- Use exact alarms when available and fall back to inexact alarms with a clear explanation.
- Reminders are capped at 25 schedulable out of 30 (5 kept free for the adhan) by `NotificationService.schedule`; there is no per-feature `ownerLimit` parameter — the global schedulable cap is enforced by `NotificationService`, and per-feature sub-caps are enforced by the feature cubits (e.g. Azkar's five).
- Keep ids unique and stable so edits and deletes cancel the old schedule.
- Check the battery-optimization exemption with `isIgnoringBatteryOptimizations` and guide the user with `requestIgnoreBatteryOptimizations` (Android-only; other platforms report `true`), with clear steps in the UI.
- Restore schedules on app start and after `BOOT_COMPLETED`.
- Use the phone's default notification sound and a dedicated channel; never ship a sound file for notifications, except the Salawat repeat reminder covered by D-008, which owns one versioned channel per sound.
- Register a tap handler per feature with `NotificationNavigation.register(owner, handler)` using the `owner:target` payload format.

## Scheduling

- `NotificationService.schedule` checks the budget of 25 schedulable out of 30 (5 kept free for the adhan), arms one alarm for the next occurrence and saves it. Scheduling the same id again replaces the pending alarm (the platform id is unchanged) and is always allowed, even at the cap.
- **Next occurrence** (`_nextOccurrence`): the first day from today to 7 days ahead whose weekday is selected and whose `hour:minute` is still in the future. With an empty weekday set nothing matches and it falls back to tomorrow at `hour:minute`.
- **Repeating alarms:** the platform repeat flag follows the weekday model. Exactly one weekday repeats weekly (`DateTimeComponents.dayOfWeekAndTime`), all seven repeat daily (`DateTimeComponents.time`). With no weekday or 2-6 weekdays one alarm cannot express the pattern, so it stays one-shot and `rescheduleAll` re-arms it on app start; the plugin's boot receiver re-registers pending alarms after a restart.
- Exact alarms (`exactAllowWhileIdle`) are used when `canScheduleExactNotifications()` is true, otherwise inexact alarms (`inexactAllowWhileIdle`). The service does not show the user an explanation when it falls back.
- **Platform id:** `AppNotification.platformId` is a 31-bit FNV-1a hash of the string id, stable across runs and releases. Two different ids can theoretically collide, but the tight reminder budget makes it unlikely.

## Notification Navigation (Deep-link)

- **Payload format:** `<owner>:<target>` (separated by `NotificationConstants.payloadSeparator`). For example, Azkar reminders use `azkar:<categoryId>`.
- **Registration:** Each consuming feature registers a `NotificationTargetHandler` via `NotificationNavigation.register(owner, handler)` during initialization (e.g. `AzkarNotificationNavigation.register()`).
- **Warm-start & Cold-start:** A warm tap (`navigate: true`, the default) is dispatched to the registered handler after the first frame (`addPostFrameCallback`) and is not stored, so `consumePending` cannot dispatch it twice. A tap that launched a terminated app is handled with `navigate: false`: it only stores `pendingPayload`, and `consumePending(router: ...)` dispatches it once the UI and router are ready.
- **Azkar target flow:** `AzkarNotificationNavigation._openCategory` navigates to `AppRoutes.azkarTasbeehHomeView` first so the shell tab is underneath, then pushes `AppRoutes.zikrListView` for `categoryId` (whose title is resolved from built-in categories or custom storage when `extra` is absent).

## Data & Storage

- Reminders are stored under `NotificationConstants.storageKey` (`active_notifications`) in the versioned envelope `{version: 1, items: [...]}`. Each item holds `id`, `owner`, `title`, `body`, `hour`, `minute`, `weekdays` and the optional `payload`; weekdays are sorted on save. The legacy plain list is still read.
- Unreadable data (bad JSON, an unexpected shape, a wrong field type) is logged, backed up once under `active_notifications_unreadable` (the first copy is kept), and treated as an empty list so startup continues.
- The shared reminder channel id is `sana_reminders` for Azkar and other consumers; Salawat repeat is the exception and posts on its own per-sound channels (see D-008).

## Edge Cases & Limitations

- **Budget:** `NotificationBudget.canAdd` compares against `schedulableLimit` and rejects a new reminder at 25 schedulable out of 30 (5 kept free for the adhan); `schedule` returns a `Failure` and arms nothing. Replacing an existing id is always allowed.
- **Atomic schedule:** the stored reminder is kept when re-registration fails; the platform alarm is replaced by id only after the new registration succeeds.
- **Cancel:** a failed platform cancel is logged and the store is still reconciled; `cancelByOwner` continues after a failure and saves the remaining list.
- **Platform errors:** `initialize`, `cancel`, `cancelByOwner`, `openNotificationSettings`, `refreshAfterPermissionChange` and the battery-optimization calls log once and degrade instead of throwing. `hasNotificationPermission`, `canScheduleExact` and `requestExactAlarms` still pass platform errors to the caller.
- **Restore is best effort:** `rescheduleAll` logs a failed reminder and continues with the rest instead of aborting the loop.
- **State views:** `AppStateView.exactAlarm` and `AppStateView.batteryOptimization` are opened by the Salawat repeat permission sheet (`salawat_repeat_permission_bottom_sheet.dart`), which is a consumer of both views; the service now exposes the battery-optimization API for the Azkar flow.
- **Accent color:** the notification color is chosen from the device brightness at scheduling time, not at delivery time.
- **Android-only scheduling:** initialization configures only `AndroidInitializationSettings`; exact-alarm queries return `false` and battery-optimization queries return `true` when no Android implementation applies.

## Decisions

### D-001: One shared notification service
- **Decision:** Define notification rules once in this service and have the Quran and Azkar specs point to it.
- **Reason:** Notifications are a shared service used by more than one feature. [Confirmed]
- **Rejected alternatives:** Repeating permission and scheduling rules in each feature spec.
- **Date:** 2026-11-28
- **Status:** Active

### D-002: Phone's default sound only
- **Decision:** Use the system default notification sound and remove the bundled `salat_ala_nabi_sound_1.mp3`.
- **Reason:** Developer decision on 2026-11-28; no custom sound is needed. [Confirmed]
- **Rejected alternatives:** A custom raw resource sound with a dedicated channel sound.
- **Date:** 2026-11-28
- **Status:** Active

### D-003: Permission UX copied from Qibla
- **Decision:** Reuse the check → rationale → request → denied-with-open-settings pattern from the Qibla location flow.
- **Reason:** Developer decision on 2026-11-28; the pattern is already organized and familiar. [Confirmed]
- **Rejected alternatives:** Letting the system prompt appear with no in-app explanation.
- **Date:** 2026-11-28
- **Status:** Active

### D-004: Minimum 15-minute gap
- **Decision:** Superseded by D-005.
- **Date:** 2026-11-28
- **Status:** Superseded by D-005

### D-005: No enforced gap between reminders
- **Decision:** Do not impose a minimum gap between two reminders.
- **Reason:** The gap did not improve delivery reliability; Android does not require it and the user may need two nearby reminders. [Confirmed]
- **Rejected alternatives:** Rejecting or merging reminders less than 15 minutes apart.
- **Date:** 2026-11-28
- **Status:** Active

### D-006: 30-reminder total budget
- **Decision:** Cap active reminders at 30 across the app and keep the last 5 free for the adhan, so features share 25 (`NotificationBudget.adhanReserve`, `schedulableLimit`); each feature spec defines its own share.
- **Reason:** Developer-approved on 2026-11-29; leaves room for prayer times, Quran memorization and Azkar while staying far below the 500-alarm limit reported on Samsung devices. [Confirmed]
- **Rejected alternatives:** No cap, or a much smaller single-digit cap.
- **Date:** 2026-11-28
- **Status:** Active

### D-007: Battery optimization guidance in settings
- **Decision:** Guide the user into the system settings screen to disable battery optimization with clear steps, rather than only showing a tip.
- **Reason:** Developer decision on 2026-11-28; a guided action is more reliable than advice. [Confirmed]
- **Rejected alternatives:** Showing a passive hint, or requesting battery-optimization exemption without explanation.
- **Date:** 2026-11-28
- **Status:** Active

### D-008: A feature may ship its own notification sounds
- **Decision:** The Salawat repeat reminder ships four bundled sounds (`salawat_nabi_1` to `salawat_nabi_4`, default `salawat_nabi_4`) and uses one notification channel per sound, with the channel id carrying a version so a replaced file gets a new channel. Every other reminder keeps the device sound.
- **Reason:** Developer decision on 2026-12-09 for this one reminder; D-002 stays in force for everything else. [Confirmed]
- **Rejected alternatives:** One shared custom-sound channel (a replaced file would keep the old sound on an existing channel), or changing D-002 for the whole app.
- **Date:** 2026-12-09
- **Status:** Active

## Verification

- Unit and widget tests live in `test/core/services/notifications/` and cover the model, budget, service, store, navigation, platform adapter and the four notification state views.
- Scroll tests confirm no unnecessary scrolling at `320×640` and `400×900`, including at text scale 1.5, in line with `.agents/standards/ui.md`.
- The developer confirmed the service on a real device (`SM A226B`) on 2026-11-29. No integration-test source exists in this repository.

## Notes

- Azkar defines its own budget: five eligible categories in total, one reminder each, no daily reset, enforced by its Cubit (it does not pass an `ownerLimit` to the service). Other consumers define theirs when wired in their own turns.
- No screenshots were captured for the shared service; screenshot work belongs to the consuming features.
- Exact alarm permission (`SCHEDULE_EXACT_ALARM`) is declared for Android 12+; the Play Console declaration remains a manual developer step.
