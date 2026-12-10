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
- **Decision:** the approved render's measurements that fall off the `AppSize` scale are built from the nearest tokens and logged here: the interval pill is 170 x 38 dp (two 48 dp step zones, a 72 dp value zone and two hairlines wide; the 40 dp height token less its border), its hairlines sit 33 dp in from each edge (`p32` + `borderWidth`), the window rows are 56 dp with a 9 dp gap (`p8` + `borderWidth`), the gap from a card to the next section header is 37.5 dp of ink (36 dp of layout, `p32` + `p4`), a section header sits 17 dp above its content (`p16` + `borderWidth`), the chosen row's mark is an 18 dp circle (`icon20` - `p2`) with an `icon12` tick, and the muted brand fills are `#7B6620` in dark and `#3C8341` in light, added to the palettes as `surfaceBrandMuted`. The render's light fill is `#3E8742`, but white on it measures 4.42:1 against the 4.5:1 floor in `ui.md:93`, so the fill is two steps darker per channel, which no eye can tell apart and which lifts the label to 4.65:1.
- **Reason:** `ui.md:21` requires the nearest token for a value off the scale and a log entry here rather than a hardcoded number. The developer approved these renders as the design source and the independent review measured the build against them.
- **Rejected alternatives:** keeping the raw numbers in the feature files (what the review flagged); rounding the rows to the 60 dp build value or the pill to a 48 dp capsule (both visible at the render's own size); a feature-local constant for the muted gold (it is a surface colour the widget uses, so it belongs in the palette).
- **Date:** 2026-12-09
- **Status:** Active
