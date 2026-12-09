# Dhikr repeat — spec

> **Status:** In progress
> **Note:** Requirements transcribed from the approved design board (`salawat-reminder-ui-final`, page 3) and the developer's messages of 2026-12-09. Nothing is marked `[x]`: the developer verifies in the running app.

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
- The slot card shows a small ring, the used count and «من 30 للتطبيق كله».
- The switch row shows «الصلاة على النبي» and, under it, a short status line: either «مفعّل · التالي <time>» or «موقوف · فعّل التذكير ليوصلك».
- The sound section lists the three sounds, each row showing its name, its duration in seconds, a preview button and the selected mark. Only one is selected.
- The interval card asks «كل كام دقيقة يوصلك التذكير», holds the stepper (minus, value, plus) and, under it, the range line «من 15 إلى 120 دقيقة، بخطوة 5 دقائق. الحفظ تلقائي.».
- The window section lists the three options as full rows and, under the section title, «السلسلة توقف عند نهاية الفترة وترجع مع بدايتها.». Choosing the custom option opens two time lines in place.
- When a permission is missing, a compact card appears with an icon, one line and a small «فتح» button; a granted permission shows no card.
- There are no bottom sheets on this screen.
- The user can preview a sound inside the screen: the row shows progress while it plays and the button switches to pause.

## Part 3: Behaviour

- Turning the switch on schedules the chain; turning it off cancels it. There is one switch, not one per option.
- The interval is saved as soon as it changes; a short notice confirms the save.
- Selecting a sound saves it immediately and changes the notification channel the reminder uses.
- The chain fires only inside the activation window: it stops at the window end and resumes at the next window start, and the interval restarts from the window start.
- A custom window may cross midnight; a window whose end equals its start is treated as all day.
- If a sound file is missing, the reminder falls back to the device sound without turning the activation off.
- At the 30-notification cap the switch cannot be turned on; a notice explains why and how to free a slot.
- The chain is restored after a device reboot and re-synced every time the app opens.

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
- Returning from the system settings continues the check with the next permission.

## Part 6: Quality assurance

- [ ] Cubit tests: every state, the toggle, interval bounds, window selection, permission order, slot cap, save failures.
- [ ] Repository and data-source tests: load, save, corrupt data, scheduling sync, cancel.
- [ ] Widget tests: each view state in dark and light, the three guidelines, no extra scrolling at the four viewports, the custom window rows, the sound rows and preview.
- [ ] Manual, on a device: notifications, exact alarms, battery exemption, reboot, force stop, light and dark, maximum text scale.
