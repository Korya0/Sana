# Salawat repeat — spec

> **Status:** In progress
> **Note:** Requirements transcribed from the approved design board (`salawat-reminder-ui-final`, page 3) and the developer's messages of 2026-12-09. The Arabic quotes follow the copy register the developer chose on 2026-12-09 (D-006). Nothing is marked `[x]`: the developer verifies in the running app.

## Goal

A repeating reminder for «الصلاة على النبي» inside the app that keeps firing with the app closed, in one of three sounds the user picks, on an interval the user picks between 15 and 120 minutes.

## Part 1: Scope

### Included
- One reminder, «الصلاة على النبي», enabled with a single switch.
- Three bundled sounds, used as delivered, one active at a time.
- An interval from 15 to 120 minutes in steps of 5, saved immediately.
- An activation window: all day, 10:00 to 22:00, or a custom range that may cross midnight.
- A slot meter showing the app-wide 30-notification budget.
- Android only; dark and light from the theme tokens.

### Out of scope
- Other adhkar (istighfar, hamdalah, tasbih) and the adhan: their screens and texts were removed from this design.
- iOS: deferred, and there is no `ios/` folder in the repository.
- Importing or recording custom sounds; the three files are fixed.
- Any server, account, or write to the repository beyond this feature.
- A changelog file: the developer asked for feature docs only.

## Part 2: The screen

- The user opens «الصلاة على النبي» from an icon with a short line of text on the home screen.
- The screen is a single page: the title, the slot card, the switch, the sound rows, the interval card and the window rows are all visible at once, with no scrolling on a phone.
- The slot card shows a small ring, the used count and «من 25 للتطبيق كله»: the 5 slots kept for the adhan are not offered, so the meter and the gate stop at the same number.
- The switch row shows «الصلاة على النبي» and, under it, a short status line: either «مفعّل · التالي <time>» or «موقوف · فعّل التذكير ليصلك».
- The sound section lists the three sounds, each row showing its name, its duration in seconds, a preview button and the selected mark. Only one is selected.
- The interval card asks «كل كم دقيقة يصلك التذكير», holds the stepper (minus, value, plus) and, under it, the range line «من 15 إلى 120 دقيقة بخطوة 5 دقائق. الحفظ تلقائي.».
- The window section lists the three options as full rows and, under the section title, «تتوقف السلسلة عند نهاية الفترة وتعود مع بدايتها.». Choosing the custom option opens two time lines in place.
- When a permission is missing, the app's own state view appears in a card: the missing permission, what it costs to skip it and its action button. Only one is shown at a time, and a granted permission shows no card.
- There are no bottom sheets on this screen.
- The user can preview a sound inside the screen: the row shows progress while it plays and the button switches to pause.

## Part 3: Behaviour

- Turning the switch on schedules the chain; turning it off cancels it. There is one switch, not one per option.
- The interval is saved as soon as it changes; a short notice confirms the save.
- Every save also shows a confirmation notification right away, with the chosen sound, naming the sound, the interval and the window, so the user can see the reminder works before waiting for the first one. A save that turns the reminder off sends no confirmation.
- Selecting a sound saves it immediately and changes the notification channel the reminder uses.
- The first reminder after a save comes one interval after the save when that moment is inside the window. When it is not, the first reminder comes at the window start: saving at 07:00 with a 10:00 to 22:00 window gives 10:00. After the first one the interval repeats from each firing.
- The chain fires only inside the activation window: it stops at the window end and comes back at the next window start.
- A custom window may cross midnight; a window whose end equals its start is treated as all day.
- If a sound file is missing, the reminder falls back to the device sound without turning the activation off.
- The app keeps 5 of its 30 notification slots for the adhan, so the reminder cannot be turned on once 25 slots are in use; the slot card counts those 25 and a notice explains why and how to free a slot.
- The chain is restored after a device reboot and re-synced every time the app opens.
- A re-sync on open or resume never moves a reminder that is still coming: it re-arms the stored time, which also makes the alarm exact once the permission is granted. Only a save or a lapsed time computes a new one; a reboot or an app update re-arms the stored time while it is still in the future.

## Part 4: Android scheduling

- A native Kotlin chain of exact alarms (`setExactAndAllowWhileIdle`), one alarm pending per firing, and each firing schedules the next before it shows the notification.
- A boot receiver rebuilds the chain after `BOOT_COMPLETED` and `MY_PACKAGE_REPLACED`.
- Without the exact-alarm permission the schedule degrades to an inexact alarm and the screen shows the delay warning.
- One notification channel per sound, and the channel id carries a version so a changed file gets a new channel.
- The azkar reminders keep the device sound and are not affected.

## Part 5: Permissions

- Order: notifications, then exact alarms, then the battery-optimisation exemption.
- A permission is requested only after checking that it is not already granted; a granted one shows no card and is skipped.
- The check runs every time the screen opens and again when the user tries to activate.
- Returning to the app re-checks the permissions and the chain, and granting the exact-alarm permission re-arms the chain as exact without another save.

## Part 6: Quality assurance

- [ ] Cubit tests: every state, the toggle, interval bounds, window selection, permission order, slot cap, save failures.
- [ ] Repository and data-source tests: load, save, corrupt data, scheduling sync, cancel.
- [ ] Widget tests: each view state in dark and light, the three guidelines, no extra scrolling at the four viewports, the custom window rows, the sound rows and preview.
- [ ] Manual, on a device: notifications, exact alarms, battery exemption, reboot, force stop, light and dark, maximum text scale.
