# Code Review Checklist Reference

Use during Passes 1, 3, and 4 of `code-review`.

## Architecture & Code
- [ ] Clean Architecture boundaries: features do not import other features; wiring stays in `core/di/` and `core/router/`.
- [ ] `sl<T>()` only in `core/di/`, route builders, and `BlocProvider.create`; Cubits registered as factories.
- [ ] `Result<T>` with sealed `Failure` handled cleanly; no swallowed exceptions; `AppLogger` uses `report: true` for unexpected errors and suppresses console logs in release.
- [ ] Nullable `copyWith` fields use `T? Function()?`; `Loading`/`Error` states preserve existing data; optimistic rollback reads latest `state`.
- [ ] Naming & keys: `FooView` (not `FooScreen`), `ValueKey` in `snake_case`, renamed persisted keys have read fallbacks.

## UI, L10n, A11y & Resources
- [ ] Value-named const tokens, `AppIcons`, `AppPressable` for taps, `AppToast` (no `SnackBar`), `AppScrollBehavior` / root `unfocus`, directional geometry (`Start`/`End`).
- [ ] No `SafeArea` around scrollables; no `LayoutBuilder` inside `SliverFillRemaining(hasScrollBody: false)`; no locked text scale; no `context.isDark` in widgets.
- [ ] User-facing strings in `gen-l10n`; RTL checked; `ScrollController`, `TextEditingController`, `StreamSubscription`, and `Timer` disposed.

## High-Sensitivity Gate (Auth, Payments, Permissions, User Data)
Apply extra scrutiny when any of these appear in the diff:
- [ ] **Auth:** tokens/credentials stored only in `SecureStorage` (never `LocalStorage`/prefs); refresh/401/logout clears user state and `SecureStorage`; no auth bypass in router redirects.
- [ ] **Payments:** server-side verification for entitlements/receipts; idempotency/double-tap guard; no trusting client-calculated prices or statuses.
- [ ] **Permissions:** just-in-time request with rationale; handles granted, denied, and permanently denied (settings redirect) gracefully.
- [ ] **User Data & Logs:** no PII, tokens, emails, or payloads logged (`AppLogger` or `print`); sensitive screens/data cleared on logout or user switch.
