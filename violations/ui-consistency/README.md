# UI consistency — phase 3

Filled in phase 3. Not a rules audit: the rule index in `../README.md` does not apply here. A finding cites consistency between two locations, not a rule id.

What it records, each with a recommendation:
- the same element built two different ways in two places;
- a card or component used in one place and not in an equivalent place, or a different card for the same job;
- the same task taking more steps in one place than another, with a proposed single flow.

Method: inspect the running app and the views, generalise the pattern, and find every instance. The salawat permission sheet (notification permission and battery-optimisation prompt together in one sheet) versus the dhikr-repeat reminder flow (notification sheet first, battery optimisation never offered) is the example that defines the pattern, not an entry to copy. Coverage includes the maktaba2 feature as it will sit against the rest of the app.

Row format:

| # | Locations compared | Pattern | Difference | Recommendation |
|---|---|---|---|---|
| UIC-001 | `path:line` vs `path:line` | e.g. one-sheet permission flow | one place splits it | unify into the single sheet |

One file per comparison area, added in phase 3.
