# Decision log

Format: `D-00X` decisions per `.agents/standards/documentation.md` (date | decision | alternatives rejected | reason).

### D-001: Adopt the project playbook as the documentation and skills system
- **Decision:** Migrate from `docs/rules/` (architecture, design system, testing and UI rules plus `FEATURE_DOCS_RULES.md`) and `docs/PLAN.md` to the playbook in `.agents/standards/`, `.agents/skills/` and `AGENTS.md`.
- **Reason:** The playbook supersedes the old rules (same content, evolved, plus skills, templates and a per-session project file). Developer approved the migration on 2026-12-08.
- **Rejected alternatives:** Keeping both systems in parallel (duplicated rules drift); deleting the old rules without an audit (project-specific content would be lost).
- **Date:** 2026-12-08
- **Status:** Active

> Project-specific deviations from the playbook are recorded under Overrides in `.agents/standards/project.md`, not here.

### D-002: The salawat repeat screen's off-scale render values
- **Decision:** the approved render's measurements that fall off the `AppSize` scale are built from the nearest tokens and logged here: the interval stepper is the `w150` width token by the `h40` height token (its 48 dp tap targets overflow the 40 dp slots), its hairlines are centred 30 dp dividers (`h30`), the window rows are at least 56 dp tall (`h56`) with a `p12` gap between the cards, a section header sits `p8` above its content, and the chosen row's mark now fills the same `icon20` box as the unchosen ring with an `icon12` tick inset (supersedes the original 18 dp `icon20` - `p2` circle: toggling a selection must not change the mark's footprint or shift the label beside it; developer decision 2026-12-12). The chosen row originally filled with a muted brand derivative (`surfaceBrandMuted`, `#7B6620` dark / `#3C8341` light, darkened from the render's `#3E8742` so white cleared the 4.5:1 floor); that token was later removed and the row now fills with `primary` and a `textOnPrimary` label (see the feature README's D-019).
- **Reason:** `ui.md:21` requires the nearest token for a value off the scale and a log entry here rather than a hardcoded number. The developer approved these renders as the design source and the independent review measured the build against them.
- **Rejected alternatives:** keeping the raw numbers in the feature files (what the review flagged); rounding the rows to the 60 dp build value or the pill to a 48 dp capsule (both visible at the render's own size); a feature-local constant for the muted gold (it is a surface colour the widget uses, so it belongs in the palette).
- **Date:** 2026-12-09
- **Status:** Active

### D-003: Role-named brand tokens intentionally repeat the primary value
- **Decision:** the role-named brand tokens (`textBrand`, `iconBrand`, `surfaceBrand`, `actionPrimary`, and `borderBrand` where it matches) intentionally repeat the `primary` literal in each palette instead of collapsing onto `primary`. Each role keeps its own token so it can diverge per role without touching the others.
- **Reason:** the roles are already diverging — `borderBrand` differs from `primary` in the dark palette (`0xFFE6C85A` vs `0xFFD4AF37`) — and future per-role corrections (for example a text brand colour adjusted for contrast on a specific surface) must not move icon, surface and action colours with it. Collapsing the duplicates would save a few repeated literals at the cost of that independence.
- **Rejected alternatives:** collapsing every duplicate onto `primary` (couples the roles: a later text-only brand tweak would silently recolour surfaces and actions); keeping only the roles that differ today (the same coupling returns for the others).
- **Date:** 2026-12-11
- **Status:** Active

### D-004: Text line height is set per role, not uniformly
- **Decision:** `height` in `AppTextStyles` stays set per role (Quran, zikr reading, dialog and compact values in `AppConstants.lineHeight*`) and unset elsewhere, rather than being set on every style or on none.
- **Reason:** the set heights are load-bearing where they are used: reading leading (Quran and zikr text) would collide or sprawl without them, dialog copy needs its looser leading, and compact labels inside buttons and chips rely on the unset (font-default) height to stay inside their capsules. Forcing uniformity in either direction breaks reading leading or button capsules.
- **Rejected alternatives:** setting `height` on every style of a size (changes compact label and button metrics); setting it on none (removes reading and dialog leading, changing every reading surface).
- **Date:** 2026-12-11
- **Status:** Active

### D-005: Third-party packages
- **Decision:** Keep the current `pubspec.yaml` set (versions pinned there), grouped by role: routing `go_router`; state `flutter_bloc`; DI `get_it` + `get`; storage `hive_flutter`; notifications `flutter_local_notifications` + `timezone` + `flutter_timezone`; location/sensors/permissions `geolocator`, `sensors_plus`, `permission_handler`; motion/UI `flutter_animate`, `flutter_svg`, `skeletonizer`, `toastification`; icons `solar_icons_flutter`, `flutter_islamic_icons`, `cupertino_icons`; preview `device_preview`; Quran `quran_library` as the local path package `packages/quran_library`; dev-only `flutter_lints`, `flutter_launcher_icons`, `flutter_native_splash`.
- **Reason:** Playbook-fixed core (`flutter_bloc`, `get_it`, `go_router` per `project.md`) plus fast local Hive storage; the remaining packages each cover one role above, and the local Quran package lets the app customize the library toolbar without widget-tree inspection (Quran README). Recorded 2026-12-12 from `pubspec.yaml` as-is.
- **Rejected alternatives:** Hand-rolling routing/state/DI/storage/notifications or platform sensor/location handling; consuming the Quran library only as an unmodified hosted dependency (blocks toolbar customization).
- **Date:** 2026-12-12
- **Status:** Active

### D-006: Quran reader has no app-owned loading UI
- **Decision:** Deviation from `ui.md` (every view handles all states; skeletons built from the real tree): the Quran reader has no app-owned loading UI and shows a blank `Scaffold` while the package-backed `QuranCubit.initialize()` / `QuranLibrary.init` runs; only the library's own indicator shows.
- **Reason:** Recorded as Quran README D-001 (developer decision 2026-12-07): the library already provides an indicator, so a duplicated app skeleton was rejected; failure still shows an inline error with retry.
- **Rejected alternatives:** An app-owned skeleton/loading widget duplicating the library indicator (the former custom `QuranLoadingSkeleton`).
- **Date:** 2026-12-12
- **Status:** Active
