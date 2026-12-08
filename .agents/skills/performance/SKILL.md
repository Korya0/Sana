---
name: performance
description: Diagnoses and optimizes Flutter app performance (frame jank, rebuilds, startup time, memory leaks, battery drain, app size) using a Measure, Bottlenecks, Optimize, Re-measure workflow in profile mode on a real device. Enforces baseline capture before edits, one change at a time, and reverting changes with no measurable win. Use when investigating slowness or optimizing runtime/size metrics. Not for bug root-cause fixes (use debugging) or routine feature implementation (use coding).
---

# Performance

Goal: resolve performance bottlenecks using evidence-based **Measure -> Bottlenecks -> Optimize -> Re-measure** on a real device in profile mode, keeping only changes that show a measurable win.

## Step 0: Intake
1. Read `.agents/standards/project.md` and `.agents/standards/performance.md`.
2. Clarify the exact target metric (frame jank/scroll, startup time, memory usage, battery, or app size), target device, and reproduction scenario.
3. Confirm measurement mode: **profile mode on a real device** for frame/CPU/memory conclusions (never debug mode or an emulator).

## Flow
| Stage | Action | Reference | Exit check |
|---|---|---|---|
| 1 Baseline | Run scenario in `--profile` on a real device; record metrics | `references/profiling-checklist.md` | Baseline numbers, device, and scenario logged before edits |
| 2 Bottlenecks | Isolate top hotspot (rebuilds, `saveLayer`, UI isolate, images, leaks, size) | `references/profiling-checklist.md` | Root bottleneck proved with DevTools or `--analyze-size` |
| 3 Optimize | Apply **one** targeted fix per `performance.md` | `.agents/standards/performance.md` | Minimal edit; `dart format`, `flutter analyze`, tests pass |
| 4 Re-measure | Re-run the exact same scenario in `--profile` on the same device | — | Measurable win confirmed; revert edit if none |

## Hard rules
1. Never draw performance conclusions from debug mode or an emulator.
2. Record the baseline (numbers, scenario, device, build mode) **before** changing any code.
3. Change **one** bottleneck at a time, then re-measure the exact same scenario.
4. Revert any optimization that does not produce a measurable improvement. Do not stack speculative micro-optimizations.
5. Preserve existing behavior and UI: run `dart format`, `flutter analyze`, and relevant tests after edits.
6. Never weaken tests or add dependencies (`pubspec.yaml`) without asking first (`AGENTS.md` Boundaries).
7. Report exact before/after metrics, device, and build mode. If no real device is attached, state so clearly and give the developer the exact `--profile` scenario to measure.

## Output checklist
- [ ] Baseline recorded (scenario, device, `--profile` mode, numbers)
- [ ] Bottleneck isolated with DevTools / `--analyze-size` evidence
- [ ] One targeted optimization applied per `.agents/standards/performance.md`
- [ ] Re-measured on same scenario and device; zero-gain edits reverted
- [ ] `dart format`, `flutter analyze`, and relevant tests pass
- [ ] Before/after table reported honestly (or manual `--profile` steps provided if no device attached)

## Gotchas
- **Profiling in debug mode:** Debug mode adds assertions and JIT overhead; numbers are invalid and mislead optimization.
- **Bundling multiple changes:** Changing 3 things at once hides which fix helped and leaves unnecessary complexity behind.
- **`saveLayer` triggers:** Wrapping large subtrees in `Opacity`, `ColorFilter`, or `ShaderMask` causes costly offscreen passes; prefer `AnimatedOpacity` or alpha colors.
- **Helper methods instead of widget classes:** Splitting `build()` into `_buildRow()` methods does not short-circuit rebuilds; extract `const` widget classes and scope `BlocSelector`/`buildWhen`.
- **Full-size image decoding:** Decoding large images for small thumbnails spikes RAM; set `cacheWidth` / `cacheHeight`.
- **Overclaiming host checks:** Passing unit tests never proves frame-time, memory, or startup improvements on hardware.
