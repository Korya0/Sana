# Data and integration

Load when: calling APIs, storing data, auth, Firebase, notifications, permissions, platform code, deep links, adding packages.
Base: Flutter architecture guide (repositories + services) and the official `flutter-*` skills for HTTP/JSON/databases.

Legend: `[DECIDE]` = choose per project (record in `project.md`). `[VERIFY]` = check before relying on it.

## Layering
- A **data source / service** talks to the outside (HTTP, DB, Firebase, platform channel) and returns raw data. Services hold no state; one per data source. A **repository** maps raw data to models/entities, applies caching/retry/refresh, and returns `Result<T>`. See `architecture.md`.
- Repositories never depend on each other; combine in a use case or the cubit.
- Models carry the JSON code; entities (when a domain exists) carry none.
- No backend in the project = no sync, no cloud progress, no accounts. Do not add them silently; the spec must say so.

## HTTP [DECIDE]
- Client: `http` for simple needs; `dio` when interceptors/cancellation are needed. One client per project, created in the injector.
- Always: base URL from config, timeouts set, auth headers in one interceptor/wrapper, cancel requests tied to disposed views.
- Map status codes/exceptions to typed failures at the boundary. Retry only idempotent requests, with backoff and a cap. Pagination in the repository.
- JSON [DECIDE]: manual `fromJson/toJson` for small models; `json_serializable`/`freezed` for many. One approach per project.

## Auth and secrets
- Tokens and PII go in `flutter_secure_storage` (Keychain/Keystore). Never `shared_preferences`, never plain files.
- No secrets in Dart source or bundled assets (assets are readable by anyone). Build-time config via `--dart-define` / `--dart-define-from-file`; treat anything shipped in the app as public.
- Firebase config files (`google-services.json`, `GoogleService-Info.plist`) are not secrets; keystores, signing passwords, server keys are.
- Token refresh happens once (single-flight); on logout clear secure storage and cached user data.
- Never log tokens, passwords, or personal data; same for analytics events.

## Local storage [DECIDE]
- Small settings/flags: `shared_preferences`. Structured/queryable data: a SQL or key-value DB (e.g. `drift`, `sqflite`) [VERIFY the package is maintained]. Secrets: `flutter_secure_storage`. One per need.
- Access only through a data source/repository. All keys in `AppStorageKeys`. Versioned schema with migrations; persisted lists/objects carry a schema version. When renaming a persisted key, read the new key with read-only fallback to the old key and write the new key only. Timestamps in UTC. Large reads/writes off the UI thread.

## Offline and caching
Each data type declares its strategy in the spec: cache-first, network-first, or stale-while-revalidate, plus freshness limit and what the UI shows offline. No strategy declared = ask. Offline is a UI state (see `ui.md`).

## Real-time
WebSockets/streams wrapped in a service exposing a typed `Stream<T>`; reconnect with backoff; close on dispose; handle background/foreground.

## Firebase (if used) [DECIDE]
Access only through services. Crashlytics and analytics initialized once in `AppInitializer`, off in debug. FCM: handle foreground/background/terminated; request permission just-in-time.

## Notifications, background work, permissions
- Request a permission when needed, with a short rationale first. Handle denied and permanently-denied (offer to open settings). Declare permissions in the Android manifest and iOS `Info.plist` strings.
- Android 13+ needs a runtime notification permission; exact alarms are restricted on newer Android; battery optimization can delay background work; iOS caps pending local notifications and does not run arbitrary background timers. [VERIFY exact limits at implementation time and record them in the spec]
- Prefer platform schedulers over polling timers. Batch work to save battery.

## Platform channels and native code
Only when no maintained package fits. Prefer typed generation (Pigeon) over hand-written maps. Wrap each plugin/OS API in a `*Platform` class in `core/services`. Native changes (`android/`, `ios/`) need approval.

## Deep links
Handled in the router (paths from `core/router`). Validate and parse parameters; unknown or malformed links fall back to a safe route. Declare intent filters / associated domains in native config (needs approval).

## Package policy (every dependency)
Before adding or upgrading a package:
1. It exists on pub.dev (agents invent names). Check the exact name.
2. Maintained: recent release, healthy issues, Dart 3 / null-safe, supports our platforms.
3. License acceptable; reasonable publisher/popularity; no abandoned forks.
4. Not replaceable by a few lines of our own code or an existing dependency.
5. Record package, version, reason, alternatives rejected in `docs/decisions.md`.
Upgrades: separate commit; run `flutter pub outdated`, then analyze and the full tests.

## Time and locale
Store UTC; convert and format at render. Never parse user-visible strings back into data.

## Verify
Repository tests with fake data sources (success, failure, empty, timeout); migration tests for schema changes; manual offline/airplane-mode pass on a real device.
