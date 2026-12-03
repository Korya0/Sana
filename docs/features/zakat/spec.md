# Spec: Zakat

> **Status:** Draft
> **Created:** 2026-11-25
> **Revised:** 2026-11-25 (copy icon and breakdown hint hidden at zero, Hijri-year reminder moved out of the screen footer, Egyptian pound only, gold vs silver nisab explanation, Zakat al-Fitr added, item explanations moved to the app bar help, debts above wealth, price-estimate notice; synced with the final UI prototype `zakat-final.html`)
> **Revised:** 2026-12-01 (prices and nisab split into two cards with an info icon on the nisab card, an info icon on every item card, all Islamic rulings re-checked against Dar al-Ifta fatwas, crop nisab changed from 653 kg to 612 kg, Zakat al-Fitr, debt, gold and crop rulings expanded in the info screens)
> **Revised:** 2026-12-01 (one price source only — `goldbroker` spot prices, no fallback provider and no separate connectivity probe; a failed fetch uses the last saved prices, or asks for manual entry when none exist. UI reference prototype added at `zakat-final.html`)
> **Revised:** 2026-12-01 (Zakat al-Fitr removed from scope by the developer; the feature now covers wealth and crops only. Silver nisab 595 g and crop nisab 612 kg confirmed; the crop info no longer mentions an alternate figure. Debts owed to me and trade-goods market value confirmed.)
> **Note:** Requirements were agreed section by section with the developer in chat on 2026-11-24 and 2026-11-25, after reviewing an interactive phone-emulator prototype. All requirements start unchecked: the prototype is not the app, so nothing is verified yet. Content rules (what is taxable and how) follow the Islamic sources the developer supplied (Dar al-Ifta al-Misriyyah, Bait al-Zakat, Ibn Baz fatwas). On 2026-12-01 every rule was re-checked against Dar al-Ifta fatwa pages, and the fatwa titles are listed at the bottom of each in-app explanation. UI layout is intentionally not part of this spec; the approved reference prototype is [`zakat-final.html`](zakat-final.html).

## Goal
Confirmed by the developer (2026-11-25).
Let an ordinary Muslim individual calculate the zakat they owe on their wealth and crops in a few minutes, with simple inputs and clear Islamic guidance, working offline and without an account.

---

## Part 1: Foundation (entry, offline, prices, thresholds)

### Entry & availability
- [ ] Tapping the Zakat icon on the home screen opens the Zakat screen.
- [ ] The Zakat feature works without an internet connection and without an account.
- [ ] The screen does not show any offline banner or notice.

### Gold and silver prices
- [ ] When the device is online, the screen shows the latest price per gram for gold karat 24, 21, 18 and for silver, in Egyptian pounds, updated automatically at most once a week.
- [ ] While the prices are being updated, the screen shows that it is updating.
- [ ] When the device is offline, the screen uses the last saved prices and shows the date they were last updated.
- [ ] If no price was ever saved and the prices cannot be fetched (offline or the single request fails), I am asked to enter the prices myself.
- [ ] When online, the app makes one attempt to fetch the prices from the single price source; there is no fallback provider and no separate connectivity check.
- [ ] If the fetch fails while saved prices exist, the saved prices are used and their date is shown.
- [ ] I can edit any gold or silver price manually, and the result recalculates immediately.
- [ ] ~~I can pull the latest available prices on demand when I am online.~~ (Removed 2026-12-03 by developer decision: manual refresh button removed from UI; weekly auto-refresh and manual price editing remain.)
- [ ] The screen shows that the prices are estimates and may differ from my local jeweler's price.
- [ ] The four prices (gold 24, 21, 18 and silver) are shown together in one prices card, each with its own edit mark, and tapping any of them opens the price editor focused on that price.

### Nisab (threshold)
- [ ] The screen shows the current nisab amount in pounds and what it is based on (gold or silver).
- [ ] I can choose whether the nisab is calculated from gold (85 grams of karat 21 gold, at its current price) or silver (595 grams).
- [ ] The nisab is its own card, separate from the prices card, and the gold/silver switch lives inside it.
- [ ] An info icon on the nisab card explains the difference between the gold and silver nisab, what Dar al-Ifta adopts, the other scholarly views (pure 24-karat gold, silver for paper money), and what it means when my wealth falls between the two.
- [ ] When my wealth reaches the nisab, the result message reminds me that zakat is due only after a full Hijri year has passed on the wealth while it stays at or above the nisab, and the breakdown and the "How is zakat calculated?" explanation repeat it.

---

## Part 2: Wealth items

### Cash and deposits
- [ ] I can enter one total for cash, current accounts, deposits, and investment certificates that exceed my basic needs.

### Gold
- [ ] I can enter the gold weight in grams and choose its karat (21, 24, or 18).
- [ ] I can mark the gold as bullion, coins, savings, or investment, or as jewelry for ordinary adornment.
- [ ] Jewelry for ordinary adornment is not counted by default, and the screen says why (most scholars, including Dar al-Ifta, do not require zakat on it).
- [ ] When I choose jewelry for adornment, an option directly under the gold field lets me include it in the calculation anyway.
- [ ] The screen shows the estimated value of my gold in pounds.

### Silver
- [ ] I can enter the silver weight in grams and see its estimated value in pounds.

### Trade goods
- [ ] I can enter one value for trade goods and for property or land bought to resell, valued at the market price at the end of the Hijri year.
- [ ] My own residence, work tools, machines, and shop furniture are not counted, and the screen says so.

### Debts
- [ ] I can enter debts others owe me that I expect to be repaid, and they are added to my wealth.
- [ ] I can enter debts I owe that are currently due, and they are deducted from my wealth.
- [ ] The info for debts owed to me explains that Dar al-Ifta zakats such a debt once, when it is received, while the Hanafi and Hanbali schools count it for every past year; the app adds it as a precaution and I can leave the field empty to follow Dar al-Ifta.
- [ ] The info for debts I owe says that installments not yet due are disputed between scholars and are not deducted.

---

## Part 3: Crops

### Crops
- [ ] I can enter the crop weight in kilograms and the irrigation method, and optionally the price per kilogram.
- [ ] The price per kilogram starts empty, and the screen shows the zakat in kilograms of crop even when no price is entered.
- [ ] When I enter a price per kilogram, the screen also shows the zakat amount in pounds.
- [ ] The irrigation choices are rain or free river water (10%) and paid machine irrigation, including solar pumps (5%).
- [ ] The screen shows whether the crop reached the crop nisab (612 kg, the figure in Dar al-Ifta fatwas) and the zakat amount.
- [ ] The crop info says that farming costs and land rent are not deducted from the crop, that rented land is zakated by the tenant, that debts do not prevent crop zakat, and that paying in cash at the harvest-day price is allowed.
- [ ] Crop zakat is calculated separately from my wealth, with no one-year condition and without being affected by my wealth nisab.

---

## Part 4: Result and guidance

### Calculation
- [ ] The wealth total is the sum of cash, gold, silver, trade goods, and debts owed to me, minus debts I owe.
- [ ] If my debts equal or exceed my wealth, the net total shows as zero and the screen tells me zakat is not obligatory.
- [ ] Wealth zakat is 2.5% of the net total when it reaches the nisab.
- [ ] The final amount is rounded up to the next whole pound.
- [ ] The total zakat shown is wealth zakat plus crop zakat.
- [ ] The total updates immediately as I type, with no calculate button.

### Below the nisab
- [ ] If my wealth is below the nisab, the screen tells me zakat is not obligatory on it.
- [ ] If my wealth is below the nisab, the amount is still calculated and shown, so I can give it voluntarily.
- [ ] If my crop is below its nisab, the screen tells me zakat is not obligatory and still shows the voluntary amount.

### Result actions
- [ ] A copy icon right beside the total copies the number and confirms the copy; it is hidden while the total is zero.
- [ ] While the total is zero, the screen shows no "tap for breakdown" hint and tapping the total does nothing.
- [ ] Tapping the total opens a breakdown that lists only the items I entered, then net wealth, nisab, wealth zakat, crop zakat, and total.
- [ ] I can clear all my entries in one action.

### Inputs and guidance
- [ ] Number fields accept Arabic-Indic digits and the Arabic decimal separator, and treat them as regular numbers.
- [ ] Each item shows what I entered in it, or a prompt to fill it when it is empty.
- [ ] Each item card has its own info icon, outside the input window, that opens that item's explanation: what belongs in it, the Islamic rulings that apply (including the disagreement between scholars where it matters), and the titles of the source fatwas.
- [ ] The gold info covers savings versus adornment jewelry, the Hanafi view, and gemstones; the silver info covers the 595 gram nisab, mixed silver, and silver jewelry.
- [ ] An info icon in the app bar opens "How is zakat calculated?", which holds the same item explanations in expandable sections.
- [ ] The "How is zakat calculated?" explanation covers the steps, the nisab, below-nisab behavior, and rounding, and advises consulting a trusted fatwa authority for special cases.
- [ ] The explanation states the difference between the gold nisab (85 grams of karat 21 gold) and the silver nisab (595 grams of silver), shows both amounts at today's prices, and says that the silver nisab is lower.

### Saved entries
- [ ] My entries and prices are still there when I reopen the app.

---

## Part 5: Quality assurance
- [ ] Verify that every Zakat feature file has complete unit and widget test coverage.
- [ ] A full integration test suite covers the complete Zakat feature flows.
- [ ] Verify the zakat calculations against hand-checked reference cases (below nisab, at nisab, above nisab, debts exceeding wealth, jewelry on and off, both irrigation rates, a crop just below and just above 612 kg).
- [ ] Verify the single price source: a successful fetch, a failed fetch with saved prices, a failed fetch with no saved prices, manual editing, and the once-a-week refresh rule.
- [ ] Verify complete responsiveness across supported screen sizes, orientations, and text scaling for every Zakat screen and state, including dialogs and bottom sheets.
- [ ] Verify complete animation and motion behavior, including transitions and gesture-driven interactions, across every Zakat screen and state.
- [ ] Capture screenshots for every Zakat screen and state, including dialogs and bottom sheets, covering all possible cases, and store them under `screenshots/zakat/` at the repository root.
- [ ] Organize and reference the Zakat screenshots in the root `README.md` and `docs/features/zakat/README.md`.
- [ ] Review all related docs and READMEs before closing the feature.

---

## Out of Scope
Decided by the developer; not part of this spec for now.

- Zakat al-Fitr: no card, sheet, fields, calculation, or strings (removed from scope by the developer on 2026-12-01). The prototype's Fitr section is ignored.
- Multiple currencies and a currency picker (decided 2026-11-25: Egyptian pound only for now).
- An info icon and explanation text inside each item's input window (decided 2026-11-25). Since 2026-12-01 the explanation opens from an info icon on the item card instead, outside the input window.
- Mixed irrigation at 7.5% (not in the sources the developer supplied; removed 2026-11-25).
- Stocks and investment funds (removed 2026-11-25; the ruling differs between sources and the developer chose to drop it for now).
- Livestock zakat: sheep, cattle, camels (not for an ordinary city user).
- Zakat on poultry, fish farming, and animals (obviously not needed).
- Zakat on buried treasure and minerals (rare).
- Gemstones as a separate item (merged into gold or trade goods).
- Monthly rental income as a separate field (saved rent falls under cash).
- Partnership and company-share details (removed; trade goods covers them).
- Business details: stale stock, dead debts, supplier debts as separate fields.
- Silver household utensils and a purity percentage.
- Separate debt fields for friends, banks, and taxes (one "debts I owe" field).
- A "Hawl has passed" switch (replaced by a permanent notice; the app does not track the user's own anniversary date).
- Paying by installments, a donate button, a pay-now button, and links to external charities (the developer wants the number and a copy icon only).
- A separate settings screen and bottom tab bar (the feature is a single screen opened from a home icon).
- User-editable zakat rate, nisab grams, and crop nisab (fixed values in the app).
- A fallback metal-price provider or an offline connectivity probe (decided 2026-12-01: one price source, one attempt, then saved prices or manual entry).
- The emulator test panel (scenario buttons and test toggles) is a testing aid and is not part of the app.

## Resolved Questions
These were agreed with the developer on 2026-12-01; there are no open questions for this scope.

- **Zakat al-Fitr:** removed from scope; it is not implemented. The prototype's Fitr section is ignored.
- **Silver nisab:** 595 g confirmed. The gram value is fixed; the silver price per gram comes from the API, and the nisab in pounds is `595 × silver price`.
- **Crop nisab:** 612 kg confirmed as the fixed value. The crop info does not mention an alternate figure; the calculation uses 612 kg.
- **Debts owed to me:** included in wealth and the field is optional. Leaving it empty follows the Dar al-Ifta view of zakat on the debt when received.
- **Trade goods:** valued at the market price entered by the user at the end of the year.
