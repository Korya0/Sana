---
name: requirements
description: Turns a raw idea, or Figma + API + requirements, into an approved feature spec before any code. Explores what the feature could include, maps constraints, shows implications, conflicts and platform differences, lets the developer decide In/Later/Out, gap-checks the inputs, then writes a concise spec.md. Use when starting a new feature or a large change, when requirements are thin or unclear, or when a spec must be derived from design and API material. Not for bug fixes, small tweaks, or refactors with no behavior change.
---

# Requirements

Goal: the developer decides WHAT is built; this skill makes sure nothing is missed, so code rarely changes afterwards. Output is an approved `spec.md`, nothing else. No code, no plan.

## When to use / skip
Use for a new feature or a change that adds user-visible behavior. Skip for bug fixes, copy or style tweaks, and refactors (see `git-and-workflow.md` change-path table). Small feature: stages A and B can be one short round; keep the spec short.

## Step 0: Intake (always)
1. Read `.agents/standards/project.md`, `docs/decisions.md`, `docs/backlog.md`, and `docs/modules/README.md` (to find overlap with existing features).
2. Collect from the developer: the idea or source material (notes, Figma link, API docs, old spec), the constraints (backend or none, offline, platforms, languages/RTL, budget, store or legal limits, things already refused), and the audience.
3. Ask at most 5 questions per round, each with your recommended default, so a one-word answer works. Do not ask what the inputs already answer.
4. Pick the mode and say it in one line:
   - **Explore** (default): requirements are thin or only an idea exists. Run A, B, C.
   - **Light**: Figma + API + requirements are all given. Skip idea generation; in A do only the constraint map, implications, conflicts and platform differences; then B (gap check, scope) and C. Add new ideas only if asked.

## Flow
Read only the reference for the stage you are in.

| Stage | Reference | Output | Stop point |
|---|---|---|---|
| A Explore | `references/explore.md` | `docs/modules/features/<feature>/discovery.md` (from `assets/discovery.md`) | Show the candidate list and questions; wait |
| B Decide | `references/decide.md` | Verdicts In / Later / Out per item; gaps resolved; backlog updated | Developer confirms the scope; wait |
| C Specify | `references/specify.md` | `spec.md` from `docs/_templates/spec.md` | Developer approves the spec |

Never start a stage before the previous stop point is answered. If the developer jumps ahead ("just write the spec"), do the missing checks in compact form, flag what was skipped under Open Questions, and continue.

## Hard rules
1. The agent never decides scope. It proposes a recommended cut with reasons; the developer decides.
2. Goal, Out of Scope and Open Questions come from the developer's answers. Leave them `Pending` until confirmed; list your own assumptions as assumptions.
3. Requirements describe what the user sees or does, one line, testable by using the app (see `documentation.md`, Specs). Never how the code works.
4. Never mark `[x]`. All requirements start `[ ]`.
5. Claims about platform limits, store policy, package support, or what other apps do need a search with source and date, or are marked `unverified`. Never guess feasibility.
6. Sensitive content (religious, medical, legal, financial, children) is never invented. Mark it "needs human verification" and name who verifies.
7. Everything Out or Later goes to `docs/backlog.md` with a reason; nothing is silently dropped.
8. Mid-way changes to a decided item are edited visibly (strike through or note), never silently.

## Output checklist
- [ ] `discovery.md` exists and holds every candidate with a verdict
- [ ] No Blocker left open (resolved or explicitly deferred by the developer)
- [ ] `docs/backlog.md` updated; `docs/decisions.md` has any project-wide decision
- [ ] `spec.md` follows `docs/_templates/spec.md`; ends with Quality assurance Part
- [ ] Feature listed in `docs/modules/README.md`; `status.md` created
- [ ] Developer approved the spec

## Gotchas
- Listing 40 ideas is not the job. Group them, recommend a cut, and let the developer answer by exceptions ("all as recommended except 7 and 12").
- The most common miss is an implication of a constraint (no backend means no accounts, sync, or remote content update), not a missing feature. Walk the constraint map before the feature list.
- A Figma frame shows one state. Missing states (loading, empty, error, offline, long text, RTL, dark) are gaps to ask about, not to invent.
- "Assume" items are still decisions: record them in Open Questions with the assumption, so the developer can overrule before coding.
- Do not copy competitor behavior as a requirement; it is a candidate with a verdict.
- Keep `discovery.md` working-level. After approval the spec is the source of truth; discovery stays as history.
