# Stage C: Specify

Goal: a concise spec the developer approves, detailed enough that implementation does not need to change it. Follow `.agents/standards/documentation.md` (Specs) and the template `docs/_templates/spec.md`. Only In items appear as requirements.

## C1. Flows and states
For each In item: the user flow in 3 to 8 steps, and a state matrix per screen (loading, empty, error with retry, offline, content, plus permission-denied or partial data if relevant). Keep this working material; requirements come from it, the matrix itself is not copied into the spec unless it is the clearest form.

## C2. UI
Each screen: Figma frame reference, or a low-fi wireframe (ASCII or a short list of elements) when no design exists. Name elements concretely ("Save button in the app bar"). Cover accessibility (labels, tap targets, focus order), l10n/RTL (mirroring, long text), responsive behavior (compact/medium/expanded), and dark mode. Do not repeat rules already in `ui.md`; reference only deviations.

## C3. Data and storage
What the feature stores or fetches, where, format, lifetime, migration on change, and what happens on failure. State the per-feature domain decision (`none` or `yes (reason)`) per `architecture.md`. Implementation detail belongs in the README later, not in requirements; here record only what the user can observe (for example "Saved items survive app restart").

## C4. Acceptance criteria
Write requirements as one-line, user-observable, testable statements ("The user can...", "When X, the user sees Y"). About 8 to 15 per Part; split past about 4 Parts or 60 requirements. Shared behavior gets its own Part. Finish with the standard Quality assurance Part from the template, adjusted only if the feature has no UI.
Do not write requirements for things the standards already enforce (tokens, directional geometry, l10n) unless the feature has a special case.

## C5. Risks and open questions
- Risks: what could force a change later (external API, platform limit, content accuracy), with the mitigation chosen.
- Open Questions: every deferred Blocker, every Assume, and anything unverified, each with its label, why it matters, and the current assumption. The developer answers these before implementation.

## C6. Decision log
Feature-specific decisions with real alternatives go into the spec's notes for the future README Decisions section, using the D-001 format. Project-wide decisions go to `docs/decisions.md`. Dates are real or `unknown`.

## C7. Write and self-check
Create `docs/modules/features/<feature>/spec.md` from the template. Header Status `Draft`. Goal, Out of Scope and Open Questions are filled from the developer's answers; unconfirmed ones say `Pending: awaiting developer confirmation`. Self-check:
- [ ] Every In item has requirements; no requirement for an Out/Later item
- [ ] Each requirement is one line, user-visible, testable
- [ ] Out of Scope lists every Out item with a reason; Later items point to the backlog
- [ ] Every screen state covered; platform differences resolved or listed as questions
- [ ] No `[x]`; no code or file names in requirements
- [ ] Quality assurance Part present

## C8. Hand-off
1. Show the spec summary: Parts, requirement counts, open questions, assumptions.
2. Developer approves (or requests edits; edit visibly).
3. On approval: set Status `In progress` only when implementation starts; create `status.md` from `.agents/skills/coding/assets/status.md`; add the feature to `docs/modules/README.md` with a README stub whose Status is `In development`.
4. Stop. Planning and coding are other steps and are not part of this skill.
