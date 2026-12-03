# Zakat

> **Last reviewed:** 2026-12-01
> **Status:** In development
> **Note:** The requirement source is [`spec.md`](spec.md) (agreed with the developer on 2026-11-25, revised 2026-12-01). The UI reference is the approved prototype [`zakat-final.html`](zakat-final.html). The feature is not implemented in this shape yet: the code currently on the `zakat` branch predates this spec and will be reworked.

## Purpose & Scope

- **Goal:** Let an ordinary Muslim individual calculate the zakat they owe on their wealth and crops in a few minutes, with simple inputs and clear Islamic guidance, working offline and without an account.
- **Out of scope:** Zakat al-Fitr (removed from scope by the developer on 2026-12-01), Egyptian pound only (no currency picker), no separate result screen, no hawl switch (the app shows a notice instead of tracking an anniversary date), no settings screen or bottom-nav tab, no livestock/minerals/gemstones/stocks, no donate or payment links, no fallback metal-price provider, and no separate offline banner.

## UI Reference

- [`zakat-final.html`](zakat-final.html) is the approved interactive prototype: one screen, a dark-green header that holds the total, a prices card, a nisab card, and two sections of item tiles that open bottom sheets.
- The prototype includes a Zakat al-Fitr card and sheet. That part is **out of scope** and must not be implemented.
- The prototype is a design reference, not production code. Its prices are simulated and its side "اختبار فقط" panel (sample scenarios, network toggle, clear-prices action) is a testing aid and is not part of the app.

## Sources of Truth

- `docs/features/zakat/spec.md`
- `docs/features/zakat/zakat-final.html`
- [Implementation plan](plan.md) — four parts: data layer, domain layer, views/widgets, cubit + linking.
- Current implementation (does not match this spec yet, to be reworked):
  - `lib/features/zakat/data/services/zakat_calculator.dart`
  - `lib/features/zakat/data/services/metal_price_service.dart`
  - `lib/features/zakat/presentation/screens/zakat_calculate_screen.dart`
  - `lib/core/router/features/zakat_router.dart`

## Glossary

| Term | Meaning |
|---|---|
| Nisab | Minimum wealth at which zakat becomes due. Gold basis: 85 g of 21-karat gold at its current price. Silver basis: 595 g of silver. |
| Hawl | A full Hijri year passing on wealth that stays at or above nisab. The app reminds the user; it does not track the date. |
| Net wealth | Cash + counted gold + silver + trade goods + debts owed to me − debts I owe (never below zero). |
| Counted gold | Gold weight converted to value, unless it is adornment jewelry and the user did not opt in. |
| Crop nisab | 612 kg (Dar al-Ifta). |
| Crop rate | 10% for rain or free river water, 5% for paid machine irrigation including solar pumps. |
| Total zakat | Wealth zakat + crop zakat in pounds. |

- The gram thresholds (85 g gold, 595 g silver, 612 kg crops) are fixed religious values. Only the per-gram metal prices are fetched from the API; the nisab in pounds is calculated from those prices.

## Architecture & Flow

The feature is planned as one screen with bottom sheets, matching the prototype. There is no separate result screen and no wizard.

```mermaid
flowchart LR
  Home[Home icon] --> S[Zakat screen]
  S --> Calc[Zakat calculator]
  S --> Sheets[Item / breakdown / help sheets]
  S <--> Store[(Local store<br/>entries + prices)]
  S --> PS[Price service]
  PS --> GB[(goldbroker spot price)]
  PS <--> Store
  Store --> Note[Last update date]
```

- The screen recomputes on every input change; there is no calculate button.
- Item tiles open bottom sheets with the fields, helper text, and the live estimated value for that item.
- The card info icons and the app-bar info icon open explanatory sheets built from one shared content source.
- Prices are fetched automatically at most once a week, or when no price is saved.

## Calculation model

| Quantity | Formula |
|---|---|
| Gold value | `grams × price of the selected karat`; 0 when the gold is adornment jewelry and “include in zakat” is off. |
| Silver value | `grams × silver price per gram`. |
| Net wealth | `max(0, cash + counted gold + silver + trade goods + debts owed to me − debts I owe)`. |
| Gold nisab | `85 × price of 21-karat gold`. |
| Silver nisab | `595 × silver price per gram`. |
| Wealth zakat | `ceil(net wealth × 2.5%)` when the net reaches the nisab; shown as voluntary when it is below. |
| Crop zakat (kg) | `crop kg × 10% or 5%`; shown in kilograms even without a price. |
| Crop zakat (cash) | `ceil(crop kg × price per kg × 10% or 5%)`; added to the money total only when a price is entered. |
| Total zakat | `wealth zakat + crop cash zakat`, rounded up to the next whole pound. |

- A crop below 612 kg still shows the voluntary amount and a “below nisab” notice.
- If debts equal or exceed the wealth, the net is zero and zakat is not obligatory.
- Crop zakat has no hawl condition and is independent of the wealth nisab.

## State & UI

- **Header:** back action, title `الزكاة`, info action, clear action, the total, a copy icon, and a status banner.
- **Total:** updates live; tapping it opens the breakdown only when there is something to show; the copy icon is hidden while the total is zero.
- **Status banner:** prioritises the missing prices, then below-nisab, then due-after-hawl, then debts-equal-or-above-wealth, then crop messages.
- **Prices card:** four editable chips (gold 24, 21, 18 and silver) plus a status line: “updating”, “manual price”, “updated today”, or the last update date.
- **Nisab card:** a gold/silver segmented control, the nisab amount, its basis, and an info icon comparing the two nisabs and the scholarly views.
- **Item tiles:** cash, gold, silver, trade goods, debts owed to me, debts I owe, and crops. Each tile shows the entered value or `أضِف`, is highlighted once it has a value, and has an info icon outside the input area.
- **Sheets:** item entry, prices (focused on the tapped price), breakdown, item explanation, nisab explanation, and “How is zakat calculated?”.
- **Clear:** clears the entries only and keeps the saved prices.

## Data & Storage

- Entries and prices are saved locally and restored on reopening; the prototype uses the key `zakat_state_v3`.
- Saved prices carry a timestamp and a source (`live` or `manual`), which drives the status line.
- Automatic refresh is attempted at most once every seven days, or immediately when no price is saved.
- There is no account, no cloud sync, and no history of previous calculations.

## Edge Cases & Limitations

- **No prices at all:** the banner asks the user to enter prices, and the gold/silver values show that the price for that karat is missing.
- **Fetch failure:** saved prices are used with their date; with no saved prices the user enters them manually.
- **Below nisab:** the amount is still shown, marked voluntary, so the user can give it.
- **Jewelry:** excluded by default with an explanatory note; the opt-in switch appears only after the jewelry type is selected.
- **Crop without a price:** zakat stays in kilograms and is not added to the money total.
- **Debts:** only currently due debts are deducted; installments not yet due are not deducted, as stated in the info sheet.
- **Rounding:** every money result is rounded up to the next whole pound.
- **Number input:** Arabic-Indic and Persian digits, the Arabic decimal separator `٫`, and thousands separators are normalised before parsing.
- **Hawl:** a permanent reminder only; the app does not ask for or store an anniversary date.

## Decisions

### D-001: One metal-price source, no fallback
- **Decision:** Fetch prices from `goldbroker` only, with one attempt and no fallback provider and no separate connectivity probe. A failure uses the saved prices, or asks for manual entry when none exist.
- **Reason:** The developer chose the simplest reliable path on 2026-12-01 and accepted manual entry as the fallback. The provider is keyless and returns the ounce price directly in the requested currency. [Confirmed]
- **Rejected alternatives:** A second provider (`gold-api` + exchange rates) and a DNS connectivity check.
- **Date:** 2026-12-01
- **Status:** Active

### D-002: Egyptian pound only
- **Decision:** All inputs, prices, nisab, and results are in EGP; there is no currency picker.
- **Reason:** Developer decision on 2026-11-25; the audience and the price source are Egyptian. [Confirmed]
- **Rejected alternatives:** The 12-currency picker in the earlier code.
- **Date:** 2026-11-25
- **Status:** Active

### D-003: One screen with live totals
- **Decision:** A single screen with item bottom sheets; every input recalculates immediately and there is no calculate button or separate result screen.
- **Reason:** Keeps the answer visible while entering and matches the approved prototype. [Confirmed]
- **Rejected alternatives:** The three-stage wizard and separate result screen in the current code.
- **Date:** 2026-11-25
- **Status:** Active

### D-004: Hawl is a reminder, not a gate
- **Decision:** The app reminds the user that a full Hijri year must pass but never blocks the result on hawl and does not track the date.
- **Reason:** Developer decision on 2026-11-25; the app cannot know the user's anniversary date. [Confirmed]
- **Rejected alternatives:** A “hawl has passed” switch or a required confirmation.
- **Date:** 2026-11-25
- **Status:** Active

### D-005: Gold nisab is 85 g of 21-karat gold
- **Decision:** The gold nisab is 85 g priced at the 21-karat rate, following Dar al-Ifta, rather than 85 g of pure 24-karat gold.
- **Reason:** The developer chose the Dar al-Ifta position on 2026-11-25; the info sheet also explains the pure-gold and silver views. [Confirmed]
- **Rejected alternatives:** 85 g of pure gold (the current code), or using silver for paper money by default.
- **Date:** 2026-11-25
- **Status:** Active

### D-006: Zakat al-Fitr is out of scope
- **Decision:** Zakat al-Fitr is not part of this feature: no card, no sheet, no fields, no calculation, and no strings. The prototype's Fitr section is ignored.
- **Reason:** Developer decision on 2026-12-01. [Confirmed]
- **Rejected alternatives:** Keeping it as a separate line outside the total.
- **Date:** 2026-12-01
- **Status:** Active

### D-007: Entries and prices persist locally
- **Decision:** Save the entries and the prices on the device and restore them when the app reopens.
- **Reason:** Developer decision on 2026-11-25 so the user does not re-enter everything. [Confirmed]
- **Rejected alternatives:** Session-only state (the current code).
- **Date:** 2026-11-25
- **Status:** Active

### D-008: Prices refresh at most once a week
- **Decision:** Refresh automatically at most once every seven days, or when no price is saved. Manual on-demand refresh button was removed from the UI by developer decision on 2026-12-03; manual price editing remains available.
- **Reason:** Metal prices do not need per-open network calls and the feature must stay usable offline. [Confirmed]
- **Rejected alternatives:** Fetching on every open, or never refreshing automatically.
- **Date:** 2026-11-25
- **Status:** Active

### D-009: Crop nisab is 612 kg
- **Decision:** Use 612 kg as the crop nisab. Do not mention an alternate figure in the crop info.
- **Reason:** Dar al-Ifta fatwas give 612 kg; the developer chose it on 2026-12-01 and asked on the same date to remove the alternative figure from the info screen. [Confirmed]
- **Rejected alternatives:** Using the alternative Azhar figure as the fixed value or mentioning it in the info screen.
- **Date:** 2026-12-01
- **Status:** Active

### D-010: Silver nisab is 595 g
- **Decision:** Use 595 g of silver as the nisab threshold. The gram value is fixed; the silver price per gram comes from the API, and the nisab in pounds is `595 × silver price`.
- **Reason:** Developer confirmed 595 g on 2026-12-01. Fetching the gram threshold from the API would confuse a fixed religious value with a market price. [Confirmed]
- **Rejected alternatives:** Fetching the 595 g value from the price API.
- **Date:** 2026-12-01
- **Status:** Active

### D-011: Debts owed to me are included
- **Decision:** A debt owed to the user is added to wealth and the field is optional.
- **Reason:** Developer confirmed the cautious Hanafi/Hanbali view on 2026-12-01; leaving the field empty follows the Dar al-Ifta view of zakat on the debt when received. [Confirmed]
- **Rejected alternatives:** Leaving debts out until received.
- **Date:** 2026-12-01
- **Status:** Active

### D-012: Trade goods use the user's market value
- **Decision:** Trade goods are valued at the market value the user enters at the end of the year.
- **Reason:** Developer confirmed the market-value view on 2026-12-01. [Confirmed]
- **Rejected alternatives:** Valuing unsold goods at purchase price.
- **Date:** 2026-12-01
- **Status:** Active

## Tech Debt / Incomplete

- The current `zakat` branch code does not match this spec: it uses 12 currencies, a three-stage wizard plus a separate result screen, a hawl gate, 85 g of pure 24-karat gold, two price providers with a DNS probe, and no persistence or crops.
- The single-screen UI and its bottom sheets are not implemented yet.
- Zakat al-Fitr is out of scope; the prototype's Fitr card and sheet are not part of the implementation.
- No screenshots have been captured and no verification run has been recorded.
- The prototype includes a test-only panel and simulated prices; neither belongs in the app.

## Verification

- Not implemented in this shape yet; no test run has been recorded for this document.
- Responsive/no-overflow implementation is an AI/implementer responsibility; screenshots and animation/motion verification are developer-owned tasks per the implementation plan.

## Screenshots

No screenshots captured yet. Until then, [`zakat-final.html`](zakat-final.html) is the visual reference. Per `docs/FEATURE_DOCS_RULES.md` (Section 6.7), capture every screen and state and store them under `screenshots/zakat/` once the UI exists. Screenshot capture and animation verification are developer-owned.
