# Pending visual checks — screenshots backlog

> الغرض: التغييرات البصرية اللي اتنفذت من صفوف `core/` (working tree على `final/refactor` فوق `c9d69bf`، 2026-12-11) والتحقق منها محتاج عين المطور على جهاز حقيقي، لأن التستات الآلية (1317 ناجح + analyze نضيف) بتثبت السلوك مش الشكل. القائمة دي موجودة هنا عشان **متتنسيتش وقت السكرينات**.
> Purpose: visible changes implemented from the `core/` violation rows; automated tests prove behavior, not appearance. At screenshot time: capture per `documentation.md` as `screenshots/<feature>/<screen>_<state>_<light|dark>.png` (replace old images, reference from the feature README `## Screenshots`), then tick the box here.

## Primary checks (requested by the developer, 2026-12-11)

| # | Check — what to verify on device | Violations rows | Screenshot target | Done |
|---|---|---|---|---|
| V1 | **State screens after the new padding** — empty/error/permission bodies in qibla, quran, salawat-repeat and azkar: top gap under the app bar is now 16 (was 48), sides 16 (was 24), content does not scroll when it fits (incl. 320px width and 1.5× text), tall content still scrolls, button pinned at the bottom. | `CORE-OVS-007` (uncapped message), `CORE-OVS-008/011` (extracted state widgets), `CORE-OVS-009/010` (directional `16/stp/16/sbp` padding), scroll ruling: `LayoutBuilder` min-height in `AppStateView._screen` when `fillHeight == null`. Files: `core/widgets_overlays_states.md` | `screenshots/qibla/qibla_<empty\|failed\|denied>_light.png`, `screenshots/quran/quran_<state>_light.png`, `screenshots/salawat_repeat/salawat_repeat_<state>_light.png`, `screenshots/azkar/azkar_<state>_light.png` (+ dark for qibla) | ☐ |
| V2 | **Help dialogs ×3 (azkar/qibla/quran)** — long step text scrolls inside its bounded box instead of overflowing, page change does not jump the dots/buttons, azkar's 16 pages of dots scroll horizontally instead of overflowing a small screen, nothing overflows on a short screen. | `CORE-OVS-001` (scroll redesign: fixed h88 step box + internal scroll), `CORE-OVS-003` (curve tokens), `CORE-OVS-005` (dot height token), `CORE-OVS-004` (page model file). Files: `core/widgets_overlays_states.md`, `features/azkar_widgets_azkar.md`, `features/qibla.md`, `features/quran.md` | `screenshots/azkar/azkar_help_light.png`, `screenshots/qibla/qibla_help_light.png`, `screenshots/quran/quran_help_light.png` (+ one dark) | ☐ |
| V3 | **Salawat-repeat pinned app bar** — scroll the screen (with a dirty draft if possible): the save action stays visible and the bar no longer floats away. | `CORE-OVS-025` (default `isPinned: true`) + `features/salawat_repeat.md` `SLW-RP-001` | `screenshots/salawat_repeat/salawat_repeat_form_light.png` | ☐ |
| V4 | **Info toast is now fixed blue in dark mode** — trigger any info-type toast in dark theme: the side bar is `infoColor` #1976D2 (was theme primary green/gold), check contrast/readability on the dark card. | `THM-009` (`infoColor` wired to `AppToastType.info`; `warningColor` deleted). File: `core/theme_constants.md` | `screenshots/core/toast_info_dark.png` (attach to whichever feature screen triggers it) | ☐ |
| V5 | **Not-found screen on a gesture-nav device** — open an unknown path / bad deep link: icon and title sit below the status bar, retry button above the gesture bar, the screen does not scroll. (No `AppScreenBottomInset` bar by developer decision; `SafeArea` wraps the state instead.) | Developer objection 2026-12-11 + final-review M1 fix; `RTD-005` (empty category key → same screen). Files: `core/router_di.md`, `core/widgets_overlays_states.md` | `screenshots/core/notfound_error_light.png` (+ dark) | ☐ |
| V6 | **Settings sections after decoupling** — appearance row: dropdown changes the theme live and the title style matches the qibla row's type scale; qibla row tap navigates; row spacing (card-owned padding, +4px vertical on the qibla card). | `CORE-OVS-031` (mode/onChanged), `CORE-OVS-034` (onTap), `CORE-OVS-035` (card padding), `CORE-OVS-036` (moved beside SettingsView), `CORE-OVS-058` (named text styles), `RTD-022` (state-driven mode). Files: `core/widgets_overlays_states.md`, `core/router_di.md` | `screenshots/core/settings_sections_light.png` (+ dark) | ☐ |

## Secondary checks (visible changes noticed during implementation — verify in the same screenshot round)

| # | Check | Rows | Done |
|---|---|---|---|
| V7 | **Edit azkar category screens load by ID** — editing a built-in category and a custom category: fields populate (brief loading state first), correct title, save works. No entity/title travels through navigation anymore. | `RTD-006`, `RTD-007`. Files: `core/router_di.md`, `features/azkar_views.md` | ☐ |
| V8 | **Form validation display** — duplicate-name (zikr/custom form), zero target (tasbeeh form): error shows on interaction and the save button gating still behaves (default became validate-on-submit with explicit opt-in where the old behavior was load-bearing). | `CORE-CTL-012`. File: `core/widgets_controls.md` | ☐ |
| V9 | **Long toast message** — trigger a long failure toast: it now grows instead of truncating at 2 lines (adjudicated primary-content rule). If the height looks absurd on a small screen, restore the 2-line cap. | `CORE-OVS-021`. File: `core/widgets_overlays_states.md` | ☐ |
| V10 | **Marquee with system animations off** — a long label under an icon button renders as static ellipsised text, no endless scrolling. | `CORE-CTL-022`. File: `core/widgets_controls.md` | ☐ |

## Device-only (no screenshot — feel/AT checks)

- Haptics: `lightImpact` now really is a light impact (was generic vibrate) — `UTL-009`, `UTL-010`. Check the feel on a real device; if too weak, say so before changing the mapping.
- Screen reader: bottom-nav tab announces "selected" once (new `Semantics(selected:)` around `AppPressable`) — `CORE-CTL-016`.
- Startup-failure fallback screen (only visible if Hive open fails at launch) — `UTL-028` safe subset in `lib/main.dart`.

## Notes

- This file is a pending-verification list, not a findings file: it does not add violation rows and does not change any counts in `violations/README.md`.
- When a check passes, tick it here and reference the screenshot from the feature README (`## Screenshots`) per `documentation.md`; replace stale images, never keep both.
