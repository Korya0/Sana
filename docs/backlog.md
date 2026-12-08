# Backlog (out of scope, kept for later)

## Screenshots
- Inventory every screen state (light + dark) and capture a documentation screenshot per state before the next merge, following `screenshots/<feature>/<screen>_<state>_<light|dark>.png`.

## Integration tests
- Rebuild `integration_test/`: one integration test plan per feature, then restore the suite.

## Logging
- Audit each feature we touch: every error and important path goes through `AppLogger` (no direct `print`/`debugPrint`, no swallowed errors), so crash reporting works app-wide once.
  - The crash service is still undecided (Firebase / Sentry); the `ErrorReporter` sink inside `AppLogger` is the integration point, and debug printing stays separate from reporting.

## Documentation
- Write READMEs for the undocumented core services: `clipboard`, `firebase`, `local_storage`, `microphone`, `volume_buttons` (index: `docs/modules/README.md`).
