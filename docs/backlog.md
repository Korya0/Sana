# Backlog (out of scope, kept for later)

## Screenshots
- Capture the outstanding frames below (light + dark), following `screenshots/<feature>/<screen>_<state>_<light|dark>.png`:
  - Azkar (Android device needed): `edit_target_count_sheet`, `home_options_sheet_volume_button_enabled`, `reminder_sheet_exact_alarm`, `reminder_sheet_permission_required`, `reminder_sheet_permission_denied`, `tasbeeh_error` (plus `azkar_home_tasbeeh_card_error` if the card strip differs).
  - Quran tasmee/microphone (needs a real device for the microphone and the tasmee engine): `reader_tasmee_mode`, `tasmee_settings_sheet`, `tasmee_result_sheet`, `microphone_permission_sheet`, `microphone_denied`, `quran_view_tasmee_recording`, `reader_word_info`.
  - Qibla (needs a real device with a magnetometer; 8 states): `qibla_compass_turn_right`, `qibla_compass_turn_left`, `qibla_compass_low_accuracy`, `qibla_compass_not_flat`, `qibla_permission_denied`, `qibla_unsupported`, `qibla_failed`, `qibla_loading`.

## Integration tests
- Rebuild `integration_test/`: one integration test plan per feature, then restore the suite.

## Logging
- Audit each feature we touch: every error and important path goes through `AppLogger` (no direct `print`/`debugPrint`, no swallowed errors), so crash reporting works app-wide once.
  - The crash service is still undecided (Firebase / Sentry); the `ErrorReporter` sink inside `AppLogger` is the integration point, and debug printing stays separate from reporting.

## Documentation
- Write READMEs for the undocumented core services: `clipboard`, `firebase`, `local_storage`, `microphone`, `volume_buttons` (index: `docs/modules/README.md`).
