# Spec: Notifications

> **Status:** Production (confirmed 2026-11-29)
> **Created:** 2026-11-28
> **Note:** This is a shared service, not a user-facing feature. The Quran and Azkar specs must follow the rules in this document instead of redefining their own notification behavior. Approved by the developer on 2026-11-29 after device testing on `SM A226B`; 850 unit/widget tests and 12 integration tests passed.

## Goal
Pending: proposed wording, awaiting developer confirmation.

---

## Part 1: Permissions

- [x] Before the first notification is scheduled, the app requests the phone's notification permission.
- [x] Before requesting a permission, the app shows a short screen that explains why it is needed and what the user must do.
- [x] When a permission is denied, the app shows clear steps and offers a button that opens the system settings.
- [x] The permission flow follows the same pattern as the location permission in the Qibla feature.
- [x] The app checks whether exact alarms are available before scheduling an exact reminder.
- [x] When exact alarms are unavailable, the app explains the limitation in plain language.
- [x] When the user grants exact alarm permission from settings, the app reschedules its notifications immediately.
- [x] When the user revokes the permission, the app switches to the inexact mode and tells the user.

---

## Part 2: Scheduling

- [x] The app uses exact alarms when the permission is granted.
- [x] The app falls back to inexact alarms when the permission is not granted.
- [x] Each scheduled notification has a unique, stable id.
- [x] Editing a reminder replaces the old schedule for that id.
- [x] Deleting a reminder cancels its schedule.
- [x] The app keeps the total number of active reminders at or below 30.
- [x] Each feature spec defines its own reminder budget within that total.
- [x] The app guides the user through disabling battery optimization for the app in system settings, with clear steps and a button that opens the right settings screen.
- [x] The app restores all active reminders after a device restart.
- [x] The app restores all active reminders when the app is opened.
- [x] Reminder times are stored in local time and recalculated across time zone and daylight-saving changes.

---

## Part 3: Presentation

- [x] Every notification uses the phone's default notification sound.
- [x] The app does not add or ship a custom notification sound.
- [x] Notifications are delivered through a dedicated channel.
- [x] Notification title and message are written in Modern Simplified Fusha in `AppStrings`.
- [x] Tapping a notification opens the screen that owns the reminder.

---

## Part 4: Quality assurance

- [x] Verify that every notification service file has complete unit and widget test coverage.
- [x] A full integration test suite covers permission, scheduling, cancellation and rescheduling flows.
- [x] Verify behavior on a Samsung device with battery saver on and off.
- [x] Verify behavior after a device restart and after a permission change in system settings.
- [x] Verify complete responsiveness of every permission screen and notification-related dialog.
- [x] No screenshots are captured for the shared service; they are deferred to the Azkar and Quran feature turns.
- [x] Review all related docs and READMEs before closing the service.

---

## Out of Scope

Decided by the developer; not part of this spec for now.

- A custom sound shipped with the app (the phone's default sound is used instead).
- Remote or push notifications.
- Notification sounds other than the phone's default.
- Streak notifications.

## Open Questions

None. Notification times are defined by the consuming features when they are wired in their own turns.
