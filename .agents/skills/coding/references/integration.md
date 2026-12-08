# Integration path (API, package, storage, auth, notifications, platform)

Read together with `.agents/standards/data-and-integration.md`. This adds the order of work; the standard holds the rules.

1. **Contract first.** Get the real contract (API docs or sample responses, package docs, platform docs). Missing fields, error shapes, auth, pagination, and limits are questions for the developer, not guesses.
2. **Verify the dependency.** Package exists on pub.dev, is maintained, supports the project's platforms and SDK versions, and its license fits. Ask before adding. Record in `docs/decisions.md`.
3. **Spike when unsure.** A tiny task that proves the risky part (a real request, a permission flow on a device) before building the feature on top. Report what was observed, not what is expected.
4. **Boundary design.** Raw data stays in data sources; the repository converts to models or entities and returns `Result<T>`. Failures are mapped at the boundary (see `architecture.md`).
5. **Fake before real.** Write the fake data source or repository first so the cubit and views are built and tested without the network or device.
6. **Failure paths are tasks.** Offline, timeout, 4xx/5xx, malformed data, permission denied, permission permanently denied, token expired. Each has a state and a test.
7. **Secrets** never in code, assets, or logs; config via the project's environment mechanism.
8. **Platform differences.** Check each shipped platform; log any difference in the feature README.
9. **Manual check list.** Anything that cannot run in tests (real device permission, real notification delivery) is listed for the developer in the Verify step.
