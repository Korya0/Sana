# Salawat repeat — spec

> **Status:** In progress
> **Created:** unknown (transcribed 2026-12-09)
> **Note:** Requirements transcribed from the approved design board (`salawat-reminder-ui-final`, page 3) and the developer's messages of 2026-12-09. The Arabic quotes follow the copy register the developer chose on 2026-12-09 (D-006). Requirement text was realigned with the shipped screen on 2026-12-11 (four sounds, draft-then-save, sound tiles, permission sheet) without marking anything `[x]`: the developer verifies in the running app.

## Goal

A repeating reminder for «الصلاة على النبي» inside the app that keeps firing with the app closed, in one of four sounds the user picks, on an interval the user picks between 15 and 120 minutes.

## Part 1: Scope

### Included
- One reminder, «الصلاة على النبي», enabled with a single switch.
- Four bundled sounds, used as delivered, one active at a time, the fourth being the default.
- An interval from 15 to 120 minutes in steps of 5, held as a draft until the user saves.
- An activation window: all day, 10:00 to 22:00, or a custom range that may cross midnight.
- Android only; dark and light from the theme tokens.

### Out of scope
- Other adhkar (istighfar, hamdalah, tasbih) and the adhan: their screens and texts were removed from this design.
- iOS: deferred, and there is no `ios/` folder in the repository.
- Importing or recording custom sounds; the four files are fixed.
- Any server, account, or write to the repository beyond this feature.
- A changelog file: the developer asked for feature docs only.

## Part 2: The screen

- The user opens «الصلاة على النبي» from an icon with a short line of text on the home screen.
- The screen is a single scrolling page with three sections: «التذكير» (the switch and the interval stepper grouped in one card), «الصوت» (the four sound tiles in one strip) and «فترة التفعيل». It scrolls only when the content is taller than the viewport.
- The save action in the app bar is enabled only when the draft differs from the saved settings and is valid.
- Each sound tile shows its disc and name. One tap picks the sound and plays it; a second tap on the playing tile stops it. Only one sound is selected, and no duration is shown.
- Choosing the custom window option opens the from/to time rows inside its card.
- There are no permission cards on the page.

## Part 3: Behaviour

- Editing the switch, interval, sound or window only changes the draft. Nothing is stored until the user taps «حفظ»; leaving the screen without saving keeps the saved settings.
- A save stores the draft, syncs the chain and shows a short notice. A save that turns the reminder on also shows a confirmation notification right away, with the chosen sound, naming the sound, the interval and the window, so the user can see the reminder works before waiting for the first one. A save that turns the reminder off sends no confirmation.
- Turning the switch on while a permission is still missing opens the permission sheet and only takes effect once every shown permission is granted; dismissing the sheet leaves it off.
- The first reminder after a save comes one interval after the save when that moment is inside the window. When it is not, the first reminder comes at the window start: saving at 07:00 with a 10:00 to 22:00 window gives 10:00. After the first one the interval repeats from each firing.
- The chain fires only inside the activation window: it stops at the window end and comes back at the next window start.
- A custom window may cross midnight; a window whose end equals its start is treated as all day.
- If a sound file is missing, the reminder falls back to the device sound without turning the activation off.
- The chain is restored after a device reboot and re-synced every time the app opens.
- A re-sync on open or resume never moves a reminder that is still coming: it re-arms the stored time, which also makes the alarm exact once the permission is granted. Only a save or a lapsed time computes a new one; a reboot or an app update re-arms the stored time while it is still in the future.

## Part 4: Android scheduling

- A native Kotlin chain of exact alarms (`setExactAndAllowWhileIdle`), one alarm pending per firing, and each firing schedules the next before it shows the notification.
- A boot receiver rebuilds the chain after `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`.
- Without the exact-alarm permission the schedule degrades to an inexact alarm.
- One notification channel per sound, and the channel id carries a version so a changed file gets a new channel.
- Tapping the notification opens the reminder screen pushed over Home, so back returns Home.
- The azkar reminders keep the device sound and are not affected.

## Part 5: Permissions

- When turning the reminder on with permissions missing, a bottom sheet lists every missing permission (notifications, exact alarms, battery optimisation) with the action that asks for it. Granted permissions are not shown.
- A permission is requested only after checking that it is not already granted; a granted one is skipped.
- The check runs every time the screen opens and again when the user tries to activate.
- Returning to the app re-checks the permissions and the chain, and granting the exact-alarm permission re-arms the chain as exact without another save.

## Open Questions

None open.

---

## Part 6: Quality assurance

- [ ] Cubit tests: every state, the toggle, interval bounds, window selection, permission order, save failures.
- [ ] Repository and data-source tests: load, save, corrupt data, scheduling sync, cancel.
- [ ] Widget tests: each view state in dark and light, the three guidelines, no extra scrolling at the four viewports, the custom window rows, the sound tiles and preview.
- [ ] Integration tests for the key flows: open the screen, turn on with a missing permission, save, and open the screen from the notification.
- [ ] Manual, on a device: notifications, exact alarms, battery exemption, reboot, force stop, light and dark, maximum text scale.
