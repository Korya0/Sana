# Git and workflow

Load when: committing, branching, opening a PR, deciding how much process a change needs, handing work between sessions or tools.
Definition of done: see `AGENTS.md` (single source).

## Which path does a change take?
| Change | Path |
|---|---|
| New feature or behavior change | Full cycle: requirements -> spec -> plan -> code -> test -> review -> docs |
| Bug fix | Debugging skill -> regression test -> fix -> review |
| Small tweak (color, spacing, text, rename) | Straight to code; analyze + format + related tests |
| Refactor with no behavior change | Short plan; existing tests pass unchanged |
| Dependency upgrade | Own branch; follow the package policy in `data-and-integration.md` |
If unsure whether a change needs a spec: if it changes what the user sees or does, or touches data or permissions, it needs one.

## Branches
`feature/<short-name>`, `fix/<short-name>`, `chore/<short-name>`. Short-lived. Never commit directly to `main`.

## Commits
- Conventional style: `type(scope): imperative summary` (`feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `perf`). Summary about 72 characters; the body says why, not what.
- One logical change per commit. Commit only when format and analyze are clean and relevant tests pass.
- Generated files: committed or not per `project.md`; never half-updated.
- Never commit secrets, keystores, `.env` files, local config, or build output.
- Agents do not commit, push, or rewrite history unless asked (boundaries in `AGENTS.md`).

## Pull requests
Title in commit style. Description: what and why; link to the spec; what was tested (exact commands and results); screenshots for UI changes; open questions. Keep PRs reviewable in one sitting; split large features at the review checkpoints defined in the plan.

## Handoff between sessions and tools
Maintain `docs/modules/features/<feature>/status.md`: done, in progress, next, open questions, decisions made, commands to resume. Update it at the end of every work session so any tool or fresh session can continue without rework.

## Automatic enforcement
Do not rely on instructions alone. Run format, analyze, and tests in a git pre-commit hook and in CI so every tool is held to the same bar.
