# Decision log

Format: `D-00X` decisions per `.agents/standards/documentation.md` (date | decision | alternatives rejected | reason).

### D-001: Adopt the project playbook as the documentation and skills system
- **Decision:** Migrate from `docs/rules/` (architecture, design system, testing and UI rules plus `FEATURE_DOCS_RULES.md`) and `docs/PLAN.md` to the playbook in `.agents/standards/`, `.agents/skills/` and `AGENTS.md`.
- **Reason:** The playbook supersedes the old rules (same content, evolved, plus skills, templates and a per-session project file). Developer approved the migration on 2026-12-08.
- **Rejected alternatives:** Keeping both systems in parallel (duplicated rules drift); deleting the old rules without an audit (project-specific content would be lost).
- **Date:** 2026-12-08
- **Status:** Active

> Project-specific deviations from the playbook are recorded under Overrides in `.agents/standards/project.md`, not here.
