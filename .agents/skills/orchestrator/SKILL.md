---
name: orchestrator
description: Coordinates the full Flutter feature and change lifecycle across Playbook skills (requirements, coding, debugging, testing, code-review, performance, documentation, build-and-release) with explicit human approval gates. Routes small tweaks, bug fixes, refactors, and full features to the right path without over-engineering, and tracks session state in status.md. Use when starting a feature, resuming multi-stage work, or unsure which skill sequence applies.
---

# Orchestrator

Goal: route each request to the lightest valid path, run the Playbook skills in order, stop at every human gate, and keep `status.md` accurate across sessions.

## Step 0: Intake & Resume
1. Read `.agents/standards/project.md` and `.agents/standards/git-and-workflow.md`.
2. If resuming a feature, read `docs/modules/features/<feature>/status.md` (and `spec.md` / `plan.md` if present) and continue from the next incomplete stage.
3. Classify the request using the routing table below before loading other skills.

## Route by request type
| Request | Path (skills in order) |
|---|---|
| **New feature or large behavior change** | Full pipeline below (`requirements` -> `coding` -> `testing` -> `code-review` -> optional `performance` -> `documentation` -> optional `build-and-release`) |
| **Small tweak** (color, spacing, text, rename) | Skip pipeline; edit directly per standards -> `dart format`, `flutter analyze`, related tests -> ask developer for screenshot if UI changed |
| **Bug or regression** | `debugging` -> `code-review` (if non-trivial) -> `documentation` (only if behavior/edge-case changed) |
| **Behavior-preserving refactor** | `coding` (Refactor path) -> existing tests pass -> `code-review` |
| **Slowness / jank / memory / size** | `performance` -> `code-review` -> `documentation` (if architecture/decision changed) |
| **Release / store prep** | `build-and-release` |

## Full feature pipeline & human gates
| Stage | Skill | Human gate before advancing |
|---|---|---|
| 1 Discover & Spec | `requirements` | **Gate 1 (Developer):** confirms `Goal`, `Out of Scope`, `Open Questions`, and approves `spec.md` |
| 2 Plan & Implement | `coding` | **Gate 2 (Developer):** approves `plan.md` (and per-phase plans); after implementation, verifies in running app and marks `[x]` |
| 3 Verify & Test | `testing` | **Gate 3 (Developer):** completes the real-device Manual Checklist (`[ ]` -> `[x]`) |
| 4 Review | `code-review` (fresh-context agent) | **Gate 4 (Developer):** approves `Must fix` resolutions, high-sensitivity changes (auth/payments/permissions/data), and merge/commit |
| 5 Optimize *(if needed)* | `performance` | **Gate 5 (Developer):** runs/confirms `--profile` real-device numbers if no device was attached |
| 6 Close Docs | `documentation` | **Gate 6 (Developer):** provides `screenshots/<feature>/` and confirms `Production` status |
| 7 Release *(when shipping)* | `build-and-release` | **Gate 7 (Developer):** approves version bump, signing/flavor config, and handles store submission |

## Hard rules
1. **Never skip a human gate.** Stop, present the artifact/result clearly, and wait for the developer's decision before starting the next gated stage.
2. **Fresh context for review:** always run `code-review` in a separate/fresh-context agent, never self-reviewing the same coding session.
3. **One active stage at a time:** finish a stage's exit check (format, analyze, tests) before advancing or handing off.
4. **Update `status.md` at every gate or session end** (`docs/modules/features/<feature>/status.md`): done, in progress, next, blockers, and exact resume command.
5. **Respect `AGENTS.md` Boundaries:** ask first before adding dependencies, editing native/CI/build config, deleting files, changing schemas/public APIs, or committing.

## Output checklist
- [ ] Request classified to the lightest valid path (no full pipeline for small tweaks)
- [ ] Each completed stage satisfied its skill's exit check and `AGENTS.md` Definition of done
- [ ] Stopped cleanly at the next human gate with exact questions/actions for the developer
- [ ] `status.md` updated for seamless resume in any tool/session

## Gotchas
- **Over-engineering small tweaks:** running `requirements` + `spec.md` for a padding or copy change wastes time; use the Small tweak path.
- **Skipping Gate 1 or Gate 2:** jumping straight from a raw idea to `coding` without approved `spec.md` and `plan.md` causes rework.
- **Self-reviewing:** running `code-review` inside the same dirty context misses assumptions; spawn a fresh agent.
- **Auto-marking `[x]`:** only the developer checks off spec requirements and real-device manual checks.
- **Lost session state:** ending a turn without updating `status.md` forces the next session to re-read the whole feature.
