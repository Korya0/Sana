# Documentation

Load when: drafting a spec, closing a feature, writing or updating feature docs, recording decisions, requesting screenshots.
Source of truth is always the code in `lib/`. Docs explain the code; they never replace it. If docs conflict with code, the code is right: fix the docs and report the conflict.
Templates: `docs/_templates/spec.md`, `docs/_templates/feature_readme.md`.

## Principle
Write what code cannot tell quickly: the goal and what is intentionally NOT done, why a decision was made (and what was rejected), flows crossing layers, edge cases, known limits. Do not write file lists, line-by-line explanations, or empty sections (delete a section with no real content). All docs are in English. Never translate identifiers or paths. One name per concept, matching the code. When describing behavior, link the actual code path (`lib/...`). Be concise: prefer tables and bullet lists; trim a section longer than one screen.

## Layout
```
docs/
  modules/README.md                  index of features and services (status, links)
  modules/features/<feature>/
    spec.md       working doc; optional after the feature closes
    README.md     permanent feature doc
    plan.md       task breakdown (working; may be deleted at close)
    status.md     session handoff (working; may be deleted at close)
    flows.md, decisions.md           only when README would exceed ~300 lines, or when the decision log itself becomes self-contained (longer than the README)
  modules/services/<service>/        same, for shared core services
  decisions.md                       project-wide decisions (packages, deviations)
  backlog.md                         out-of-scope ideas kept for later
screenshots/<feature>/<screen>_<state>_<light|dark>.png     (repo root)
```
Feature and service folder names are lowercase `snake_case`. Start with a single README; split only past about 300 lines or when a section becomes self-contained, including when the decision log itself becomes self-contained (longer than the README). Link any extra file from the README.

## Lifecycle
`spec.md` (Draft -> In progress -> Done, awaiting production confirmation) -> developer confirms production -> essentials move into `README.md` (dropped or deferred requirements go to Tech Debt / Incomplete) -> spec is kept (status `Production (confirmed YYYY-MM-DD)`) or deleted. Never delete a spec whose unique content is not yet merged. While a spec exists, the README status is `In development`. Small features may skip the spec and go straight to a short README.
Behavior, flow, or decision changes update the docs in the same task. Cosmetic-only changes do not.
Before modifying a feature, read its feature README (and its spec if it exists).

## Specs
1. A requirement describes what the user sees or does, one line, testable by using the app ("The user can...", "Tapping X does Y"). Never how the code does it. Implementation details go in the README under Edge Cases or Data & Storage. Keep one voice; merge details that always go together (an icon and its name) into one bullet, and split behaviors that can be verified separately.
2. Group by screen or topic (`###`), about 8 to 15 requirements per Part; split a feature past about 4 Parts or 60 requirements. Shared behavior gets its own Part. Name UI elements concretely.
3. Limitations and rejected ideas go under Out of Scope (mandatory, with a short reason each), never under Requirements.
4. Goal, Out of Scope, and Open Questions come from the developer. The agent leaves them "Pending" and asks. Open Questions are answered before implementation; the agent never picks answers itself and lists its own assumptions.
5. `[x]` only when implemented AND verified in the running app, confirmed by the developer. Never from reading code.
6. Mid-development changes: edit the spec visibly (strike through or a short note), never silently.
7. Every spec ends with a Quality assurance Part: cubit/repository/use-case/validator tests; widget tests for each view state; integration tests for the key flows; responsiveness across sizes, orientations, and text scale including dialogs and sheets; animation and motion; screenshots of every state; docs review before closing.
8. A partly built feature: derive the draft from code, list what is still missing as `[ ]`, ask the developer to confirm Goal and Out of Scope, record choices already made as decisions with their reasons.
9. Requirements arriving from Notion, chat, or other notes are converted to this layout; when they come from old notes or completion is unknown, say so in the header Note. Extra suggestions only when asked. Feasibility questions are researched, not guessed. After the spec is ready, compare it with the code and report: exists, missing, in code but not in spec.

## Feature README
Sections (delete those without real content): Purpose & Scope, Sources of Truth (3 to 6 key files), Glossary, Architecture & Flow (one Mermaid diagram), State & UI (non-obvious only), Data & Storage, Edge Cases & Limitations, Decisions, Tech Debt, Screenshots. Header: `Last reviewed` and `Status` (Stable | In development | Deprecated). Typical size 80 to 200 lines. Mermaid only for diagrams. No pasted code beyond a short essential snippet.

## Decisions
A decision is a strategic choice with real alternatives (architecture, storage, data model, a trade-off). Defensive guards (`isClosed`, double-tap protection) are not decisions; they go in Edge Cases. Format (max about 6 lines):
```
### D-001: <title>
- Decision / Reason / Rejected alternatives / Date (when made, or `unknown`) / Status: Active | Unconfirmed | Superseded by D-00X
```
Never delete an old decision; mark it superseded. Package additions, Figma deviations, and architecture overrides are logged in `docs/decisions.md`; feature-specific ones in the feature README.

## Truthfulness
Behavior claims come from the code. A reason ("why") cannot be proven from code: ask the developer, or write it with `[Inferred]` and status `Unconfirmed`. `[Confirmed]` sparingly. Untagged means verified from code; do not tag every line. A decision's date is when it was made, not when it was documented; never copy today's date into old decisions. `Last reviewed` is the only field that uses the documentation date.

## Screenshots (the developer takes them)
After any visible change (resize, spacing, new or removed element, color, type, icon, layout restructure) the agent asks the developer to capture the affected view/state, stored as `screenshots/<feature>/<screen>_<state>_<light|dark>.png`. Replace the old image; never keep stale ones. Reference them under `## Screenshots` in the feature README. Applies to cosmetic changes too.

## Checklist (before finishing a task)
- [ ] Behavior/flow/decision changed -> docs updated, `Last reviewed` updated
- [ ] Sources of Truth are 3 to 6 files and still exist
- [ ] Decisions are real choices; unconfirmed reasons tagged; dates real or `unknown`
- [ ] No duplicated content; empty sections removed
- [ ] Feature listed in `docs/modules/README.md`
- [ ] Screen changed -> screenshot requested
