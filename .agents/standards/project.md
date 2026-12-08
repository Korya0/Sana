# Project specifics

Loaded every session. Fill in per project; keep it short. Anything here overrides the Global standards; every override carries a reason.
Fixed for every project (do not ask): Cubit/Bloc, GetIt, go_router, Clean Architecture feature-first, `View` naming, gen-l10n from the start.

Playbook version copied from: `<tag or date>`

## Identity
- App name / bundle id:
- Platforms shipped: [ ] Android  [ ] iOS  [ ] Web  [ ] Desktop
- Minimum OS versions:
- Flutter / Dart version (pinned):
- Shipped languages (default first): [ ] en  [ ] ar  ...   RTL: yes/no

## Per-project decisions
| Topic | Choice | Reason |
|---|---|---|
| Backend / Firebase | none / name + base URL source | |
| HTTP client | http / dio / n.a. | |
| JSON / models | manual / json_serializable / freezed | |
| Local storage | shared_preferences / drift / sqflite / other | |
| Themes | single / light+dark / more | |
| Fonts (cover every shipped script) | | |
| Generated files committed? | yes / no | |
| Route isolation | per-feature routers (default) / app-layer only | |
| Optional widget test for no-needless-scroll | yes / no | |

## Design tokens (values)
- Seed/primary color:   secondary:   error:
- Spacing scale:   Radius scale:
- Breakpoints (compact / medium / expanded):
- Figma file link:
- Figma deviations that always apply (e.g. mirrored Row order for RTL):

## Commands
```
Run:        flutter run
Codegen:    dart run build_runner build --delete-conflicting-outputs   (if used)
Flavors:    flutter run --flavor dev --dart-define-from-file=config/dev.json
Build:      see the Build and Release skill
```
(Format, analyze, test are in `AGENTS.md`.)

## Dependencies in use
Package - version - why. (Details in `docs/decisions.md`.)

## Environments and config
Where config lives, how flavors map to environments, how secrets reach the build (never committed).

## Domain terminology (if any)
One name per concept, used in code and docs (e.g. the feature/collection name vs the single item).

## Overrides
- `Override: <rule in standards>` -> <what we do instead> -> <why>

## Known gotchas (add a line each time an agent fails the same way)
-
