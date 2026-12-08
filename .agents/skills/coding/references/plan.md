# Stage 1: Plan

Goal: for ONE phase, a short ordered list of small tasks the developer can approve in minutes. Write `docs/modules/features/<feature>/plan-<id>.md` from `assets/phase-plan.md` (a single-phase feature uses the master `plan.md` itself, see `phases.md`). No code in this stage.

## Steps
1. Read the master plan, this phase's spec requirements, and the Quality assurance Part. Read one existing feature in the project as the shape to copy (folders, cubit, DI, route, tests).
2. List the work in dependency order, bottom up: data (models, data sources, repository contract + Impl + fake) -> domain if the spec chose it -> cubit/state -> view and widgets -> DI and route registration -> l10n strings -> tests that are not already written with each task.
3. Each task: what it produces, which spec requirements it covers (by Part and line), the check that proves it (command or manual step), and size (about an hour or less; split otherwise).
4. Mark checkpoints: after each group of tasks that gives something the developer can run or look at.
5. List what needs the developer first: dependencies to add, permissions, native config, API keys or contract details, Figma gaps, unanswered Open Questions.
6. List risks and unknowns; for an unknown (platform limit, package behavior), schedule a small spike task first and research it with a source, do not guess.

## Rules
- Every spec requirement maps to at least one task; every task maps to a requirement. Anything else is out of scope: ask.
- Test tasks are part of each task, not a final batch.
- Touch only the files this phase owns (master plan). A needed change outside them goes to the master plan, not an edit.
- Keep the plan under about 40 lines. It is a working doc and may be deleted when the feature closes.

## Stop point
Show a summary: number of tasks, checkpoints, things needed from the developer, risks. Wait for approval or edits. Edit visibly.
