# Stage B: Decide

Goal: the developer fixes the scope; all gaps are closed or consciously deferred. Update `discovery.md` in place.

## B1. Effort and dependencies
For each candidate not already refused: effort S (hours), M (a day or two), L (several days or risky), and `depends on` IDs. Flag anything that adds a new package, native config, a permission, or a store-form change; those are "ask first" items in `AGENTS.md`.

## B2. Scope decision
1. Propose a recommended cut: group items as **In**, **Later**, **Out**, each with a one-line reason. Base it on the stated goal and constraints, not on what is easy to build.
2. Present it compactly (a table). The developer answers by exceptions ("all as recommended except C-07 In, C-12 Out").
3. Record the final verdict and the developer's reason for every item. Dependencies must be consistent: an In item cannot depend on an Out item; if it does, raise it.
4. Conflicts from A4 and platform differences from A5 each get a recorded choice.
The verdicts are the developer's. Do not mark an item In because it is cheap.

## B3. Gap check
Compare every input (Figma, API docs, written requirements, old spec) against each other and the scope. Classify each finding:
- **Blocker**: cannot specify without an answer (API field missing, screen contradicts requirement, unknown behavior on failure).
- **Ask**: needs a decision but has a sensible default; propose it.
- **Assume**: low risk; state the assumption.
- **Note**: for information only.
Checks:
- Every In item has a screen or a defined non-UI behavior; every screen maps to an In item.
- Every screen has all states: loading, empty, error with retry, offline, content, plus long text, large text scale, RTL, dark mode if shipped.
- Every API call used has request, response, errors, auth, pagination, and rate limit defined; every field shown exists in the response.
- Navigation: entry points, back behavior, deep links, state after returning.
- Copy: every string is provided or marked "to write"; sensitive copy is marked for human verification.
- Figma values off the token scale (log per `ui.md`).
Use Figma tools to read frames when a Figma link is given; do not guess from a description.

## B4. Backlog
Append every Out and Later item to `docs/backlog.md`: ID, one line, verdict, reason, date, source feature. Project-wide choices made here (a package, a data policy) go to `docs/decisions.md`.

## Stop point
Show the final scope table and the open Blockers/Asks. Proceed to stage C only when the developer has confirmed In/Later/Out and every Blocker is resolved or explicitly deferred (then it becomes an Open Question in the spec).
