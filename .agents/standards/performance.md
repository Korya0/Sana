# Performance

Load when: writing widgets/lists/animations/startup code, reviewing, or investigating slowness, jank, battery, memory, app size.
Base: docs.flutter.dev/perf/best-practices. Prevention rules apply while writing; the measurement workflow is for the Performance skill.

## Prevention rules (apply while writing)
1. `const` constructors and const widgets wherever possible.
2. No expensive work in `build()` (parsing, sorting large lists, creating controllers, I/O). It can run every frame.
3. Keep `build()` small. Split big widgets into classes by encapsulation and by how often parts change.
4. Rebuild narrowly: scope `setState` low; `BlocBuilder` with `buildWhen`, or `BlocSelector`, on the smallest subtree.
5. Widget classes over helper methods (const widgets short-circuit rebuilds; functions do not).
6. Long or unbounded lists/grids: lazy builders (`ListView.builder`, `GridView.builder`, slivers). A short fixed list can be a plain `ListView`. Stable `Key`s for stateful items that reorder.
7. Avoid intrinsic-size widgets (`IntrinsicHeight/Width`) inside lists and grids.
8. Minimize `saveLayer` triggers: `Opacity` on large subtrees, `ShaderMask`, `ColorFilter`. Prefer `AnimatedOpacity`, `FadeInImage`, or pre-baked assets. Confirm in DevTools when in doubt.
9. Dispose what you create: `AnimationController`, `TextEditingController`, `FocusNode`, `ScrollController`, stream subscriptions, timers, listeners. Cubits cancel subscriptions in `close()`.
10. Move heavy synchronous work off the UI isolate (`Isolate.run` / `compute`): large JSON parsing, image processing, big sorts.
11. Images: appropriately sized assets; `cacheWidth`/`cacheHeight` for large images shown small.
12. Startup: keep `main()` light; defer non-critical initialization in `AppInitializer` until after the first frame.
13. Battery: no polling timers when a callback or platform scheduler exists; batch network/disk work; stop streams and animations when not visible.
14. Memory: do not hold `BuildContext`, large lists, or decoded images beyond their view's life.
15. App size: avoid heavy packages for small needs; check with `flutter build apk --analyze-size` before release.

Do not micro-optimize beyond these rules without a measurement.

## Measurement workflow (for the Performance skill)
1. Profile mode on a REAL device, never debug mode, and not an emulator for conclusions.
2. DevTools Performance view: frame times against the frame budget (about 16 ms at 60 Hz), rebuild counts, jank frames. Memory view for leaks.
3. Record the baseline (numbers, scenario, device) BEFORE changing anything.
4. Change one thing at a time; re-measure the same scenario.
5. Report before/after with device and build mode. Keep only changes that show a measurable win.

## Review checklist
- [ ] Lists lazy; no heavy `build()`; consts present
- [ ] Everything created is disposed
- [ ] No work in `build()`; heavy work off the UI isolate
- [ ] No unnecessary rebuilds from broad state subscriptions
- [ ] No polling/timers that can be callbacks
