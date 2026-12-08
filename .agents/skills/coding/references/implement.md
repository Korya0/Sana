# Stages 2 to 4: Implement, Verify, Hand-off

## Implement (per task)
1. Say which task you start (one line). Load the standards that task needs; do not load everything.
2. Write the smallest code that satisfies the task, in the shape of the existing feature. Tokens and l10n from the start; no raw values or user-visible literals.
3. Write the task's tests with it (see `testing.md`). Fakes over mocks; deterministic.
4. Run `dart format .`, `flutter analyze`, and the tests the task touches. Fix until clean. Report the exact commands and results.
5. Codegen: if the project uses it, run the project's command (`project.md`); never edit generated output.
6. Tick the task in this phase's plan file. Do not touch spec `[ ]`.
7. At a checkpoint: run the full `flutter test`, summarize what the developer can now see or run, and give the exact steps to try it. Wait if the plan says to.

When something unexpected appears:
- Spec gap or contradiction: stop, state it, propose options with a recommendation, ask. Do not choose.
- Needs a new dependency, permission, native or build change, schema change: stop and ask first.
- A bug in existing code you depend on: report it; fix only if it blocks the task and the developer agrees; start with a failing test.
- A platform or package behavior you are unsure about: search official docs, cite source and date, or mark `unverified` and ask.

## Verify
1. List every requirement the work covers and how to check it in the running app (short numbered steps with expected result). Include states: loading, empty, error with retry, offline; and RTL, large text, dark mode when shipped.
2. Ask the developer to run it and report. Only the developer marks `[x]`, after seeing it work. Failures become tasks; fix and ask again.
3. Ask for documentation screenshots of every new or changed view and state, per `documentation.md`.
4. Run the whole suite once more and report the exact result. State what could not run (no device, no network).

## Hand-off
1. Update the phase row in `status.md` (from `assets/status.md`): done, in progress, next, open questions, decisions made, commands to resume.
2. Docs per `documentation.md`: README stub or update, `docs/modules/README.md`, decisions, `Last reviewed`.
3. Remind the developer of what is theirs: `[x]`, screenshots, commit, independent review (code review skill or a fresh agent).
4. Stop. Commits and pushes happen only when asked.
