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
- **Decision:** the approved render's measurements that fall off the `AppSize` scale are built from the nearest tokens and logged here: the interval stepper is the `w150` width token by the `h40` height token (its 48 dp tap targets overflow the 40 dp slots), its hairlines are centred 30 dp dividers (`h30`), the window rows are at least 56 dp tall (`h56`) with a `p12` gap between the cards, a section header sits `p8` above its content, and the chosen row's mark is an 18 dp circle (`icon20` - `p2`) with an `icon12` tick. The chosen row originally filled with a muted brand derivative (`surfaceBrandMuted`, `#7B6620` dark / `#3C8341` light, darkened from the render's `#3E8742` so white cleared the 4.5:1 floor); that token was later removed and the row now fills with `primary` and a `textOnPrimary` label (see the feature README's D-019).
- **Reason:** `ui.md:21` requires the nearest token for a value off the scale and a log entry here rather than a hardcoded number. The developer approved these renders as the design source and the independent review measured the build against them.
- **Rejected alternatives:** keeping the raw numbers in the feature files (what the review flagged); rounding the rows to the 60 dp build value or the pill to a 48 dp capsule (both visible at the render's own size); a feature-local constant for the muted gold (it is a surface colour the widget uses, so it belongs in the palette).
- **Date:** 2026-12-09
- **Status:** Active
