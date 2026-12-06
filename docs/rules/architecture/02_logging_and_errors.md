# Logging & Errors

## Logging

- One place logs an error — not every layer. The `catch` site logs, converts the
  error to a `Failure` and returns `Result.failure`; the Cubit translates it to a
  state with a message and does not log (stream `onError` handlers are the
  exception).
- Every error and every important path goes through `AppLogger` — no direct
  `print` / `debugPrint`, and no error is swallowed silently.
- Always `on Object catch (error, stackTrace)` — never a bare `catch` and never
  `on Exception`.
- When there is an exception, log `error:` and `stackTrace:` together; use a
  message-only log when there is no exception.
- Log message: `'<ClassNameWithoutImpl>: <operation> failed'` with the same scope
  in every layer (no `Impl` in the name).
- The crash-reporting service is not decided yet (Firebase / Sentry): the
  wiring stays behind a small sink interface inside `AppLogger`, and debug
  printing stays separate from sending.
- Only `error` (and `warning` if wanted) is sent to the service — never
  `debug` / `info`.
- The stack trace is always sent with an error.
- Unexpected errors (`FlutterError.onError` and `PlatformDispatcher.onError`)
  are routed to the service too, not only through `AppLogger`.
- Never log sensitive user data.
- When the code changes, update the logging inventory in `docs/PLAN.md`.

## Errors & results

- Define error types: `CacheFailure` for storage, `LocationFailure`,
  `SensorFailure`, `PermissionFailure`, `GeneralFailure` for app/init/settings
  and `UnknownFailure` for the unexpected.
- Return every result as `Result<T>`, built with `Result.success` /
  `Result.failure` and consumed with pattern matching (`switch` / `if case`).
- An error travels up through the layers: data → Cubit → UI.
- The error state carries a `String message`, not a `Failure`, and may keep the
  last known data.
- Never let a raw exception leak to an upper layer.
