# Master plan: <Feature Name>

> **Spec:** `spec.md`
> **Created:** YYYY-MM-DD
> **Size:** small (single phase) | split into phases
> **Split approved by developer:** pending

## Needs from the developer first
- [ ] <dependency / permission / native config / API detail / Figma gap / Open Question>

## Phases
| ID | Phase | Spec lines covered | Depends on | Parallel-safe with | Plan file | Status |
|---|---|---|---|---|---|---|
| P0 | Foundation (only if shared pieces exist) | | none | none | `plan-p0.md` | not planned |
| P1 | | | P0 | | `plan-p1.md` | not planned |

(Single-phase feature: one row, and its task table goes in this file instead of a separate plan file.)

## File ownership
| Phase | Owns (creates and edits) |
|---|---|
| P1 | `lib/features/<feature>/<its folders>`, `test/<same paths>` |

## Shared files (edited only by Foundation or Integration)
`pubspec.yaml`, injector, app router, route constants, ARB files, shared tokens, <others>.

## Integration phase
Wires phases together, edits shared files, runs the full suite and cross-phase checks.

## Risks and unknowns
- <risk or unknown> -> <spike or mitigation>
