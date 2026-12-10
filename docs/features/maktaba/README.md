# Maktaba

> **Last reviewed:** 2026-12-10
> **Status:** In development

## Purpose & Scope

- **Goal:** Let the user browse and read thousands of Islamic books from inside the app, with search, download on demand, and access from Settings. (Original wording confirmed in the spec: «تمكين المستخدم من تصفّح وقراءة آلاف الكتب الإسلامية من داخل التطبيق، مع البحث والتحميل عند الحاجة، والوصول إليها من الإعدادات».)
- **Out of scope:** PDF files; bookmarks and reading-position persistence; cloud sync; separate reader font/night settings; a Quran reader or Quran text search inside the library (the Quran already exists in Sana); Bible and comparative-religion books; editing or annotating texts; background download of the whole library; covers fetched from the internet (Google Books / Open Library — near-zero coverage on this index and covers must work offline); cover cards in search results and the reader info sheet; a horizontally scrolling cover carousel (one scroll container per screen). Confirmed by the developer — see the spec's Out of Scope for the full list with reasons.

## Sources of Truth

- `lib/features/maktaba/presentation/views/maktaba_home_view.dart`
- `lib/features/maktaba/presentation/views/maktaba_books_view.dart`
- `lib/features/maktaba/data/repositories/maktaba_repository_impl.dart`
- `lib/features/maktaba/presentation/widgets/common/maktaba_cover_card.dart`
- `lib/core/router/features/maktaba_router.dart`

## Glossary

| Term | Meaning |
|---|---|
| OpenITI | The open-source Arabic text corpus the bundled index and downloadable book texts come from. |
| Category key | One of the 11 category identifiers: `tafsir`, `hadith`, `fiqh`, `aqeedah`, `seerah`, `tarajim`, `history`, `language`, `adab`, `akhlaq`, `turath`. |
| Cover card | A book cover drawn inside the app (`MaktabaCoverCard`): category color + geometric pattern + category label/icon, title, author, and death year or file size. No image is downloaded. |
| Recent book | A book id the user read, stored newest first; powers the home "متابعة القراءة" row. Merely opening its details does not record it. |
| Tafsir source | One of the 8 ayah-by-ayah tafsirs fetched per surah from `spa5k/tafsir_api`. |
| Hadith source | One of the 9 hadith collections fetched section by section from `fawazahmed0/hadith-api`. |
| Mirror | The jsDelivr CDN rewrite of a `raw.githubusercontent.com` URL (`MaktabaConstants.mirrorUrl`). |

## Architecture & Flow

```mermaid
flowchart LR
  S[Settings card] --> H[MaktabaHomeView]
  H --> B[Books grid<br/>cover cards]
  H --> G[Global search]
  H --> LS[Library settings]
  B --> N[MaktabaNavigation.openBook]
  N --> R[Reader / Tafsir views<br/>openReader marks the book read]

  subgraph Domain
    H --> HC[MaktabaHomeCubit]
    HC --> UC[Use cases]
    UC --> IR[MaktabaRepository]
  end

  subgraph Data
    IR --> RI[MaktabaRepositoryImpl]
    RI --> CAT[Bundled index<br/>assets/json/maktaba/openiti.json]
    RI --> REM[http downloads<br/>raw.githubusercontent / jsDelivr]
    RI --> CACH[Hive box maktaba_cache]
    RI --> KV[AppKeyValueStore<br/>settings + recent ids]
  end
```

The index (7,695 rows) ships inside the app; book texts read online stay in memory for the session and are not written to the device — only an explicit download saves a book, so everything downloaded works offline.

## State & UI

- **Home:** sealed `MaktabaHomeState` — `Initial` → `Loading` → `Loaded` / `Error`. `Loaded` carries `categories`, `totalBooks`, `recentBooks`, and `showTotalCard`. A recent-books or settings failure never blocks the home; an empty row or a visible card is shown instead (`maktaba_home_cubit.dart`).
- **Total-books card:** its close action removes it permanently via `hideHomeTotal`; a failed save keeps the card and shows an error toast. The choice is not exposed as a setting, so the card cannot be restored.
- **Recent row:** shown only after at least one book was read; up to 10 covers (`AppConstants.maktabaRecentBooksLimit`) in a horizontally scrollable row. A `RouteAware` wrapper on the home reloads it in place when a pushed route pops, so a just-read book appears without a skeleton. The book is recorded when «قراءة» opens the text, not when its details page is viewed.
- **Books list:** `AppSliverGrid.count` with 3 columns and `AppConstants.maktabaCoverAspectRatio` (0.72) of `MaktabaCoverCard`; live title/author filter and a sort sheet (title / death year).
- **Cover card:** every text block is wrapped in `FittedBox(scaleDown)` + a width constraint, so text scale 1.5 shrinks instead of overflowing the fixed cell.
- **Readers:** OpenITI reader (passages, chapter section sheet, in-book search, info sheet) and hadith reader (section picker); tafsir flow is surah list → ayah view.

## Data & Storage

- **Bundled index:** `assets/json/maktaba/openiti.json` — 7,695 positional rows `[id, title, author, …, sizeKb, category, isShia]` (`MaktabaConstants.catalogAsset`).
- **Downloaded texts:** Hive box `maktaba_cache`, keys prefixed `text:` — separate from the app settings box, so "clear cache" never touches settings or recent ids. Online reads (OpenITI text, hadith sections, tafsir surahs, and the supporting Quran text) never write here; `downloadBook` is the only writer, and a downloaded tafsir includes the shared Quran file so it reads fully offline. Downloads request 1 MB byte ranges in sequence and join them before saving; a mirror that ignores `Range` falls back to a single response.
- **Settings keys:** `maktaba_use_jsdelivr`, `maktaba_hide_shia`, `maktaba_home_total_hidden`; **recent ids:** `maktaba_recent_book_ids` (all via `AppKeyValueStore`).
- **Limits:** search results 200 (`MaktabaConstants.searchLimit`), in-book search 300, large-book confirmation above 15 MB (`largeBookKb`), stored recent ids capped at 20 (`maktabaRecentBooksStoredLimit`), displayed at 10.
- **Cover palette:** `AppColorsCommon.maktabaCoverColors` (11 fixed colors, theme-independent), accessed through `maktabaCoverColor(key)`.

## Edge Cases & Limitations

- **Recent ids that no longer resolve** (index change, Shia hidden) are skipped by `getRecentBooks`, not deleted.
- **Marking a book read never blocks opening** (`MaktabaNavigation._markOpened`): it is awaited before the reader pushes so the recent row is ready on return, and a storage failure is swallowed so the book still opens.
- **Unknown category key** falls back to the `turath` cover color, so a cover is never transparent.
- **Mirror toggle** only affects new downloads; already cached texts stay readable.
- **Hide-Shia** filters category counts, search results, and the recent row on the next load — nothing is rewritten in storage.
- **Large books** show a confirmation dialog before the download starts; cancelling does not open the reader or mark the book opened.
- **Offline:** works fully offline for anything already downloaded; no offline banner is shown. Deleting one downloaded tafsir keeps the shared Quran text while another downloaded tafsir still needs it.
- **Source markup:** stripped at parse time in `lib/features/maktaba/data/parsers/maktaba_parsers.dart` for every book kind (OpenITI, hadith, tafsir) — Markdown cover images and bare URLs, `@TAG@<number>` markers such as `@QUR@014`, `ms` manuscript markers, `AUT`/`NOTMATCH` heading tags, and markup symbols (`| * ~ # < > { } [ ] \ ^ $ % &` and backticks/underscores) never reach the reader as text.
- **No Latin text:** nothing in Latin letters surfaces anywhere in the library. Catalog rows whose title or author contains Latin letters are skipped at parse time (7450 of 7695 rows remain), source/license display values are Arabic-only, hadith grades are arabized (a grade that stays partly Latin is dropped), and Latin words are stripped from book texts by the same marker cleaning.

## Decisions

### D-001: Bundled index with on-demand downloads, no backend
- **Decision:** Ship the catalog as an asset; download book texts from open sources on first use and cache them locally.
- **Reason:** Confirmed model in the spec — the feature must work offline after the first download and run without an account or server. [Confirmed]
- **Rejected alternatives:** A hosted backend/API (cost, availability), downloading the whole library upfront (size, time).
- **Date:** 2026-11-30
- **Status:** Active

### D-002: Pushed route from Settings, no bottom-nav tab
- **Decision:** The settings screen's "المكتبة" card pushes `/maktaba`, outside the shell — same pattern as Qibla.
- **Reason:** Confirmed requirement; the library is an occasional destination, not a primary app section. [Confirmed]
- **Rejected alternatives:** A bottom-navigation tab (would make it a primary section).
- **Date:** 2026-11-30
- **Status:** Active

### D-003: Covers drawn locally inside the app
- **Decision:** Book covers are painted by `MaktabaCoverCard` (category color + pattern + text); no cover image is ever fetched.
- **Reason:** Developer choice after the feasibility check — Google Books rate-limited/needs an API key, Open Library covers ≈ 0 for this corpus, and covers must work offline. Adds only a few KB of Dart, no assets or packages. [Confirmed]
- **Rejected alternatives:** Google Books thumbnails, Open Library covers, bundling cover images per book.
- **Date:** 2026-12-01
- **Status:** Active

### D-004: Dedicated cover color palette in AppColorsCommon
- **Decision:** 11 fixed category colors live in `AppColorsCommon.maktabaCoverColors`, identical in light and dark, documented in `docs/design_system/01_theme.md`.
- **Reason:** Developer choice — covers must keep white text readable and must not change with the theme. [Confirmed]
- **Rejected alternatives:** Reusing theme surfaces (colors shift between light/dark), deriving colors from category icons.
- **Date:** 2026-12-01
- **Status:** Active

### D-005: Three-column cover grid for the books list
- **Decision:** The category books list is a 3-column `AppSliverGrid` of cover cards.
- **Reason:** Developer choice (Q4), matching the reference design. [Confirmed]
- **Rejected alternatives:** The original single-column book tiles (kept only for search results), a 2-column grid.
- **Date:** 2026-12-01
- **Status:** Active

### D-006: "متابعة القراءة" recent row on the library home
- **Decision:** After the first book is opened, the home shows up to 3 recently opened covers above the category cards; tapping one reopens the book.
- **Reason:** Developer choice (Q1 = a, most recent first), hidden until there is something to show. [Confirmed]
- **Rejected alternatives:** No recent section; a separate recent-books screen.
- **Date:** 2026-12-01
- **Status:** Superseded by D-009

### D-009: Recent row records reads, refreshes on return, shows ten
- **Decision:** A book enters «متابعة القراءة» only when its text is opened (`MaktabaNavigation.openReader`, recorded before the reader pushes); merely viewing details does not record it. The home reloads in place when a pushed route pops (`RouteAware` + `AppRouteObserver`) without a loading skeleton; up to 10 covers (`AppConstants.maktabaRecentBooksLimit`), hidden until at least one read.
- **Reason:** The user asked that opening a book's text make it appear immediately in the recent row; details-only views should not count as reads. [Confirmed]
- **Rejected alternatives:** Recording on details view; fixed three-cover row; reloading with a full-screen skeleton; a separate recent-books screen.
- **Date:** 2026-12-04
- **Status:** Active

### D-010: Total-books card can be removed permanently
- **Decision:** The home total-books card has a close action that hides it for good, persisted as `hideHomeTotal` / `maktaba_home_total_hidden`; it is not exposed as a setting and cannot be restored. A failed save keeps the card and shows an error toast.
- **Reason:** The user explicitly requested permanent deletion with no restore from Settings. [Confirmed]
- **Rejected alternatives:** Session-only hide; a settings toggle to restore; resetting the stored flag when settings are saved.
- **Date:** 2026-12-04
- **Status:** Active

### D-011: Maktaba files split to at most 100 lines

- **Decision:** Every file in `lib/features/maktaba/` stays at or under 100 lines. Extracted widgets and helpers live in their own files under public, responsibility-based names; the original file re-exports them where existing imports must keep working.
- **Reason:** Developer requested the 100-line ceiling for this feature and chose proper extraction over Dart `part` files. [Confirmed]
- **Rejected alternatives:** `part`/`part of` splits (the giant classes stay one class artificially divided across files); leaving oversized files as they are.
- **Date:** 2026-12-09
- **Status:** Active

### D-007: Covers only in the category list and the recent row
- **Decision:** Search results and the reader info sheet keep list tiles; cover cards appear only in the category grid and the home recent row.
- **Reason:** Developer choice (Q2) — keeps search results dense and the reader sheet informational. [Confirmed]
- **Rejected alternatives:** Cover cards everywhere (denser search, slower to scan).
- **Date:** 2026-12-01
- **Status:** Active

### D-008: Hive + AppKeyValueStore instead of dart:io/path_provider
- **Decision:** Downloaded texts go in a Hive box, settings and recent ids in `AppKeyValueStore`; no `dart:io` file APIs anywhere in the feature.
- **Reason:** Web is a supported platform, and file-path APIs do not exist there; both stores already work on every platform. [Inferred]
- **Rejected alternatives:** `path_provider` + plain files (breaks Web), shared_preferences for texts (unsuitable for large bodies).
- **Date:** unknown
- **Status:** Unconfirmed

## Tech Debt / Incomplete

- Spec Part 7 QA is still open: full integration-test suite, responsiveness/motion verification across sizes and text scales, and screenshots for every screen and state.
- Spec requirement checkboxes stay unchecked until the developer verifies each one in the running app.

## Verification

- `flutter analyze`: no issues (2026-12-01).
- Unit/widget tests: 1093 passing (2026-12-01), 160 of them in `test/features/maktaba/`, including a text-scale 1.5 overflow test for the cover card.
- Integration tests: not yet written (pending, see Tech Debt).

## Screenshots

Pending — no screenshots captured yet. The developer must capture every screen and state under `screenshots/maktaba/` (naming: `<screen>_<state>_<light|dark>.png`) and this section will reference them: library home (with and without the recent row), category books grid, cover cards close-up, OpenITI reader, hadith reader, tafsir surah list and ayah view, search (intro/results/empty/error), library settings, and the large-book confirmation dialog — in light and dark.
