# Flutter Profiling & Size Checklist

Use during **Baseline** and **Bottlenecks** to capture real metrics and locate the true hotspot.

## Measurement commands
- Run profile mode on real device: `flutter run --profile -d <device-id>`
- Startup trace: `flutter run --profile --trace-startup -d <device-id>`
- Android size breakdown: `flutter build apk --analyze-size --target-platform android-arm64`
- Android AAB size breakdown: `flutter build appbundle --analyze-size --target-platform android-arm64`

## Symptom -> DevTools / Check -> Common causes (`performance.md`)
| Symptom | What to inspect | Typical bottlenecks |
|---|---|---|
| **UI jank / dropped frames** (>16ms @ 60Hz) | DevTools **Performance** -> Frame Chart, **Track Widget Builds** | Heavy work in `build()`; broad `BlocBuilder` without `buildWhen`/`BlocSelector`; helper methods instead of `const` widget classes; non-lazy `Column`+`SingleChildScrollView` or `IntrinsicHeight` in lists |
| **Raster / GPU jank** | DevTools **Performance** -> Raster thread, **Highlight Repaints / Offscreen Layers** | `Opacity` on large subtrees, `ShaderMask`, `ColorFilter` (`saveLayer`); missing `RepaintBoundary` on fast-animating subtrees; huge un-cached images |
| **Main-thread stalls** | DevTools **CPU Profiler** (Flame Chart) | Sync JSON parsing, big sorts, or image processing on UI isolate -> move to `Isolate.run` / `compute` |
| **Memory growth / OOM** | DevTools **Memory** -> Diff Snapshots before/after navigation, Image cache | Undisposed `AnimationController`, `ScrollController`, `TextEditingController`, `StreamSubscription`, `Timer`; decoded images without `cacheWidth`/`cacheHeight`; retained `BuildContext` |
| **Slow cold startup** | `--trace-startup` (`startUpInfo.json`), `main()` & `AppInitializer` | Blocking awaits in `main()` before `runApp()`; heavy SDK init before first frame |
| **Battery drain** | DevTools **CPU** / Network / Logs during idle | Polling `Timer.periodic` instead of callbacks/platform schedulers; unstopped animations/streams off-screen |
| **Large APK/IPA** | `--analyze-size` output in DevTools **App Size** | Unused/heavy packages, uncompressed/oversized assets, unused fonts or locales |
