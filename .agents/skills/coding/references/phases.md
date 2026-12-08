# Stage 1: Slice into phases

Goal: split the approved spec into phases small enough to plan, build, and verify on their own, and independent enough to run in parallel when that helps. Output: the master `docs/modules/features/<feature>/plan.md` from `assets/plan.md`. No code and no task lists yet.

## 1. Decide the size
| Spec size | What to do |
|---|---|
| About 15 requirements or fewer, one area | Single phase. The master plan is the plan: one phase row plus its task table. No Foundation, no Integration phase. |
| Several areas, or more than about 20 requirements | Split into phases as below. |
| Cannot tell | Slice by the spec's Parts and ask the developer to confirm. |
The developer may override: "one phase", "one phase at a time", or "parallel where safe". Follow that.

## 2. How to slice
1. Start from the spec's Parts or topics. One phase is a vertical slice (data to view) for one user-facing area, about 8 to 20 requirements. Split a bigger one; merge tiny ones.
2. Foundation phase P0 exists only if several phases need the same thing first: new packages or native config (after approval), storage init and schema versioning, shared models or repository contracts, route constants, shared widgets or tokens, l10n setup. Keep it minimal. Anything only one phase needs belongs to that phase. No shared pieces means no P0.
3. Integration phase last, only if phases need wiring: shared-file edits, home or navigation links, full suite, cross-phase checks, integration tests, docs. A feature whose phases already registered themselves needs none.
4. A requirement belongs to exactly one phase. Spec lines not covered by any phase are a gap: fix the split.

## 3. Dependencies and parallel work
- Phase B depends on A only if B uses A's code or data. If two phases need the same piece, move it to P0 or make one depend on the other.
- Phases with no dependency between them and disjoint files are parallel-safe. Mark them; everything else is sequential.
- Parallel is an option, not a requirement. With one agent, or a tool without subagents, run the phases in order; the plans work the same way.
- A phase can be handed to a fresh agent with only: the master plan, its own plan file, its spec lines, and the standards.

## 4. File ownership (prevents collisions)
- Each phase owns its folders and its tests and never edits another phase's files.
- Shared files (`pubspec.yaml`, injector, app router, route constants, ARB files, shared tokens) are edited only by P0 or Integration. A phase needing a line there lists it under "Handed to the integration phase" instead of editing.
- Prefer one DI function and one route list per phase, so Integration adds one call each.
- ARB keys: each phase uses its own key prefix and its own block.
- Parallel phases use separate branches (`feature/<feature>-<phase>`) and merge in dependency order.

## 5. When things change
- Spec change mid-way: update the spec visibly, then the master plan and affected phase plans; say which phases are affected. Finished phases are reopened only if their requirements changed.
- A phase needs something outside its ownership: stop, raise it, update the master plan visibly. Do not edit around it.
- A phase is blocked (missing input, failed spike): mark it blocked in the table and continue other independent phases.
- Two phases turn out to collide: serialize them and note why.

## Stop point
Show the table (phases, requirement counts, dependencies, what is parallel-safe, shared files) and what the developer must provide first. Wait for approval or edits.
