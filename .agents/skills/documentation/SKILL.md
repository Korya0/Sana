---
name: documentation
description: Writes, updates, and closes Flutter feature and project documentation per documentation.md, turning specs and lib/ code into concise feature READMEs, Mermaid flow diagrams, decision logs, module index updates, and developer screenshot requests. Enforces code-first truthfulness, English docs, no invented reasons or [x] marks, and removing empty sections. Use when closing a feature, documenting existing code, or updating decisions. Not for product discovery/specs (use requirements).
---

# Documentation

Goal: keep project and feature docs accurate, concise, and aligned with `lib/` so any developer or agent can understand intent, flows, and decisions without reading every file.

## Choose the path
| Situation | Path |
|---|---|
| Closing a completed feature (`spec.md` -> `README.md`) | Full flow below |
| Documenting an existing undocumented feature | Read `lib/` first -> write `README.md` with `[Inferred]` reasons where unconfirmed -> ask developer |
| Logging a project-wide decision or backlog idea | Update `docs/decisions.md` or `docs/backlog.md` directly per `documentation.md` |
| Cosmetic/UI tweak only | Request updated developer screenshot(s) only; no full doc rewrite |

## Step 0: Intake
1. Read `.agents/standards/documentation.md` and `.agents/standards/project.md`.
2. Inspect `docs/modules/features/<feature>/` (`spec.md`, `README.md`, `status.md`), `docs/_templates/feature_readme.md`, and `docs/modules/README.md`.
3. Read the feature's actual code in `lib/` — `lib/` is always the source of truth over older docs.

## Flow
| Stage | Action | Reference | Exit check |
|---|---|---|---|
| 1 Verify vs Code | Compare `spec.md` / existing docs against `lib/`; note any drift | `.agents/standards/documentation.md` | Conflicts resolved in favor of `lib/` and reported |
| 2 Write README | Fill `docs/_templates/feature_readme.md` (Goal, 3–6 Sources of Truth, Mermaid flow, State/Data/Edge Cases); drop empty sections | `docs/_templates/feature_readme.md` | Concise (~80–200 lines), English, no file lists or code dumps |
| 3 Decisions & Index | Log real strategic choices (`D-00X`, mark old ones `Superseded`); update `docs/modules/README.md` | `.agents/standards/documentation.md` | Unconfirmed reasons tagged `[Inferred]`; index updated |
| 4 Screenshots & Close | Request developer screenshots if UI changed; update `Last reviewed` and `Status` | `.agents/standards/documentation.md` | Screenshot request sent; developer confirms production close |

## Hard rules
1. **Truthfulness:** `lib/` is the source of truth. If docs conflict with code, update docs to match `lib/` and report the conflict.
2. Never invent a "why" for a decision — ask the developer, or write it with `[Inferred]` and `Status: Unconfirmed`. Never copy today's date onto old decisions (use the real date or `unknown`).
3. Never mark a spec requirement `[x]` or feature status `Production` yourself — only the developer confirms production verification.
4. Write all docs in English. Never translate code identifiers, widget names, or file paths; use one term per concept matching `lib/`.
5. Delete empty template sections; never write file-by-file lists or pasted code blocks. Split into `flows.md` / `decisions.md` only past ~300 lines.
6. After any visible UI change, ask the developer to capture `screenshots/<feature>/<screen>_<state>_<light|dark>.png` and link them under `## Screenshots`.

## Output checklist
- [ ] `README.md` matches `lib/` with 3–6 valid `Sources of Truth` files and a Mermaid diagram
- [ ] Empty sections removed; no file lists or large code snippets
- [ ] Decisions use `D-00X` format, real/unknown dates, and `[Inferred]` where unconfirmed
- [ ] `docs/modules/README.md` updated with feature link and status
- [ ] Developer screenshots requested if UI changed; `Last reviewed` updated

## Gotchas
- **Stale `Sources of Truth`:** renaming or moving Cubits/Repositories leaves dead paths in the README; verify every listed path exists.
- **Fake decision dates:** putting today's date on an older architecture choice misleads future readers; use `unknown` if the real date is not in git/notes.
- **Empty template boilerplate:** leaving `## Glossary` or `## Tech Debt` empty adds noise — delete any section without real content.
- **Deleting old decisions:** never erase a reversed choice; keep it and set `Status: Superseded by D-00X`.
- **Missing index update:** writing a great feature README without adding it to `docs/modules/README.md` hides it from future sessions.
