---
name: coding
description: Implements an approved feature spec in a Flutter project, task by task, following the project standards. Slices larger work into phases with their own short plans (run one by one or in parallel), implements in small verified steps (format, analyze, tests after each), asks the developer to verify in the running app, then updates status and docs. Also covers integrating an API/package/platform feature and refactoring with no behavior change. Use after a spec is approved or for a refactor or integration. Not for requirements discovery, bug diagnosis, or small tweaks (color, spacing, text).
---

# Coding

Goal: turn an approved spec into working, verified code with minimal rework. The work is sliced into phases; each phase has its own small plan, so phases can run one by one or in parallel (several agents). The developer approves the plans and verifies in the app; the agent never marks `[x]`.

## Choose the path
| Situation | Path |
|---|---|
| Approved `spec.md` exists | Full path below, phase by phase |
| Wiring an API, package, storage, auth, notification, or platform feature | Full path + read `references/integration.md` |
| Restructure with no behavior change | `references/refactor.md` (short plan, existing tests stay unchanged) |
| Small tweak (color, spacing, text, rename) | Skip this skill: edit, format, analyze, run related tests |
| No spec but behavior changes | Stop; use the `requirements` skill first |

## Step 0: Intake
1. Read `.agents/standards/project.md`, the spec, `status.md` (if resuming), and `docs/decisions.md`.
2. Load only the standards the first task needs (table in `AGENTS.md`).
3. Open Questions in the spec that affect the work must be answered by the developer first. Do not choose answers.
4. Check the git state: on a `feature/` branch, clean tree. If not, ask.
5. Given a specific phase (for example "build phase P3"), read the master `plan.md` and work on that phase only.

## Flow
| Stage | Reference | Output | Stop point |
|---|---|---|---|
| 1 Slice | `references/phases.md` | Master `plan.md` (from `assets/plan.md`): phases, dependencies, file ownership | Developer approves the phase split |
| 2 Plan a phase | `references/plan.md` | `plan-<id>.md` (from `assets/phase-plan.md`) | Developer approves that phase plan |
| 3 Implement a phase | `references/implement.md` | Code and tests, task by task | After each checkpoint |
| 4 Verify a phase | `references/implement.md` (Verify) | Verification request | Developer marks `[x]` |
| 5 Hand-off | `references/implement.md` (Hand-off) | `status.md`, docs updated | Phase done |

Stages 2 to 5 run per phase. A small single-area feature is one phase (see `phases.md`, size); a multi-area feature is never planned or built in one pass. An agent given one phase works only on that phase (see ownership in `phases.md`).

## Hard rules
1. No code before that phase's plan is approved, and never one plan for a whole multi-Part feature. If the work grows beyond the spec, stop and update the spec; do not patch around it.
2. One task at a time; each task ends with format, analyze, and the tests it touches passing. Never batch many tasks before running them.
3. Follow the standards; do not restate or override them. A needed deviation is asked about, then logged in `docs/decisions.md`.
4. Ask first (see `AGENTS.md` Boundaries): dependencies, native or build config, deleting files, public API or schema changes, commits. Verify every package on pub.dev before proposing it.
5. Tests come with the code: unit tests for cubits, repositories, use cases, validators; widget tests per view state. A bug found mid-way starts with a failing test.
6. Never weaken, skip, or delete a test to get green. Never hand-edit generated files.
7. Report exactly what ran and its result. Never write "tested" or "works" for something not executed.
8. No `[x]`, and no Goal, Out of Scope, or Open Questions written by the agent.
9. Do not commit, push, or rewrite history unless asked.

## Output checklist
- [ ] Phase split approved; each phase plan approved before its code
- [ ] Every task done with format and analyze clean and related tests passing
- [ ] New dependencies and deviations logged in `docs/decisions.md`
- [ ] Verification requested; screenshots requested for visible changes
- [ ] `status.md` updated; feature README stub or update per `documentation.md`

## Gotchas
- Agents drift into inventing structure. Copy the shape of an existing feature in the project before creating folders.
- States are the usual miss: loading, empty, error with retry, offline. The spec lists them; build them in the same task as the view, not later.
- `isClosed` after every `await` in a Cubit, `context.mounted` after every `await` with a context.
- A "while I am here" cleanup is a separate change. Note it in `status.md`, do not do it.
- A failing test is information. Fix the cause; if the test is wrong, say why and change it deliberately.
- Long tasks: update `status.md` mid-way, so a fresh session or another tool can resume.
