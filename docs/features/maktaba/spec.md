# Spec: Maktaba

> **Status:** In progress
> **Created:** 2026-11-30
> **Note:** Requirements start unchecked. The bundled index, readers, and library
> settings are implemented in this task; each requirement is checked only after
> the developer verifies it in the running app.

## Goal

تمكين المستخدم من تصفّح وقراءة آلاف الكتب الإسلامية من داخل التطبيق، مع البحث
والتحميل عند الحاجة، والوصول إليها من الإعدادات.

---

## Part 1: Entry and home

### Settings entry

- [ ] The settings screen shows a "المكتبة" card that opens the library.
- [ ] The library opens as a pushed screen outside the bottom navigation.

### Library home

- [ ] The home screen shows the total number of available books.
- [ ] The home screen shows one card per category with its book count and icon.
- [ ] The available categories are tafsir, hadith, fiqh, aqeedah, seerah,
      tarajim, history, language, adab, akhlaq, and turath.
- [ ] Tapping a category opens its books list.
- [ ] When at least one book has been opened, the home shows a "متابعة القراءة"
      section with the cover cards of the most recently opened books, above the
      category cards.
- [ ] The recent-books section stays hidden until a book has been opened.
- [ ] The recent row shows at most three covers and fits the screen width
      without horizontal scrolling.
- [ ] Tapping a recent cover card opens that book — its details page for
      OpenITI books.
- [ ] The app bar has a search action that opens the global book search.
- [ ] The app bar has a settings action that opens the library settings.
- [ ] The category counts hide Shia-tagged books when the hide-Shia setting is
      on.

---

## Part 2: Browsing a category

### Books list

- [ ] The books list shows the category title and the number of matching books.
- [ ] Each book appears as a colored cover card showing the category name and
      icon at the top, the book title and author in the middle, and the author's
      death year or the file size at the bottom.
- [ ] Every category has its own cover color from a dedicated palette, with a
      subtle geometric pattern over the color.
- [ ] The books appear in a three-column grid.
- [ ] The user can filter the list live by book title or author.
- [ ] The user can sort the list by title or by author death year.
- [ ] Tapping an OpenITI book opens its details page. Hadith collections open
      the reader directly.
- [ ] The user can filter the list live by book title or author.
- [ ] The user can sort the list by title or by author death year.
- [ ] The books list shows an empty state when no book matches the filter.
- [ ] The hadith category lists the nine hadith collections from the open
      sources before the indexed hadith books.
- [ ] The tafsir category lists the eight ayah-by-ayah tafsirs before the
      indexed tafsir books.

### Book details

- [ ] Opening an OpenITI book shows a details page with its title, author,
      death year, category, file size, source, and license.
- [ ] The details page shows whether the book is saved on the device.
- [ ] When the book is not saved, the page offers "تحميل" and "قراءة".
- [ ] Tapping "قراءة" opens the reader immediately and reads the text online
      without saving it to the device.
- [ ] Tapping "تحميل" downloads the text and saves it on the device.
- [ ] A book larger than 15 MB asks for confirmation before downloading.
- [ ] While downloading, the page shows progress and does not start a second
      download.
- [ ] A failed download shows an error and the download can be retried.
- [ ] When the book is saved, the page offers "حذف التحميل", which removes the
      saved text after a confirmation and keeps the reading position.
- [ ] Deleting the download returns the page to the not-saved state.

---

## Part 3: Reading

### OpenITI reader

- [ ] The reader shows the book title in the app bar.
- [ ] Opening a book that is not saved reads the text online; the reader never
      downloads or saves the book by itself.
- [ ] Opening a saved book reads it from the device, so it works offline.
- [ ] Re-entering a book resumes at the last chapter or section and at the
      saved scroll position.
- [ ] The reader shows the book passages as readable cards.
- [ ] The reader shows a section entry for every chapter that has a title.
- [ ] Selecting a section filters the passages to that chapter.
- [ ] Selecting "all" restores every passage.
- [ ] The user can search inside the book by word or phrase.
- [ ] Clearing the search restores the previous section view.
- [ ] The reader shows an info action with the book author, source, and
      license.
- [ ] The reader shows loading and error states, and retrying a failed download
      works.

### Hadith reader

- [ ] A hadith book opens on its first section, or on the last read section
      when one was saved.
- [ ] The reader shows a section picker with every section of the collection.
- [ ] Selecting a section loads and shows that section's hadiths.
- [ ] Each hadith shows its number and, when present, its grade note.

---

## Part 4: Ayah-by-ayah tafsir

- [ ] Selecting one of the eight tafsirs opens the surah list.
- [ ] The surah list shows the surah name and its ayah count.
- [ ] Opening a surah shows every ayah with its tafsir text.
- [ ] Re-entering a tafsir opens the last read surah at its saved scroll
      position.
- [ ] An ayah without tafsir in the selected source shows a clear placeholder.
- [ ] The tafsir view shows loading and error states with retry.

---

## Part 5: Search

- [ ] The search screen has a field for a book title or author.
- [ ] Results appear for the whole index, capped at the first 200 matches.
- [ ] Each result shows the category and the book subtitle.
- [ ] Opening an OpenITI result opens its details page; opening a hadith
      result opens the reader.
- [ ] The screen shows an empty state when nothing matches.
- [ ] The screen shows a guidance message before the first search.

---

## Part 6: Library settings

- [ ] The settings screen shows the downloaded-text size on the device.
- [ ] The user can clear all downloaded texts after a confirmation.
- [ ] The size returns to zero after clearing.
- [ ] The user can switch downloads to the jsDelivr mirror.
- [ ] With the mirror on, new downloads use jsDelivr and cached texts stay
      readable.
- [ ] The user can hide Shia-tagged books.
- [ ] Hiding or showing Shia-tagged books updates the category counts on the
      next visit.
- [ ] The screen explains that texts come from open sources, download on first
      use, and work offline afterwards.

---

## Part 7: Quality assurance

- [ ] Verify that every feature file has complete unit and widget test coverage.
- [ ] A full integration test suite covers the complete feature flows.
- [ ] Verify complete responsiveness across supported screen sizes,
      orientations, and text scaling for every feature screen and state,
      including dialogs and bottom sheets.
- [ ] Verify complete animation and motion behavior, including transitions and
      gesture-driven interactions, across every feature screen and state.
- [ ] Capture screenshots for every feature screen and state, including dialogs
      and bottom sheets, covering all possible cases, and store them under
      `screenshots/maktaba/` at the repository root.
- [ ] Organize and reference the feature screenshots in the root `README.md` and
      the feature `docs/features/maktaba/README.md`.
- [ ] Review all related docs and READMEs before closing the feature.

---

## Out of Scope

Confirmed by the developer; not part of this spec for now.

- PDF files (the source index is plain text).
- Bookmarks (manually saved places). Automatic reading-position persistence was
  moved back into scope on 2026-12-01.
- Cloud sync of downloaded books or settings.
- Separate reader settings for font size or night mode (the app theme and
  reading settings already cover the rest of the app).
- A Quran reader or Quran text search inside the library (the Quran already
  exists in Sana). Quran text is fetched only as supporting data for the
  ayah-by-ayah tafsir views.
- Bible and comparative-religion books.
- Editing or annotating book texts.
- Downloading the whole library in the background.
- Book covers fetched from the internet such as Google Books or Open Library
  (those sources cover almost none of this index, and covers must work offline;
  the developer chose covers drawn locally inside the app).
- Cover cards in search results and in the reader info sheet (the developer
  confirmed covers only for the category list and the home recent row).
- A horizontally scrolling cover carousel (the app allows one scroll container
  per screen).

## Open Questions

- **Scope of the details page for the hadith and tafsir sources:** the
  developer skipped this question on 2026-12-01. The details page, the
  explicit download/delete actions, and online reading are implemented for
  OpenITI books only; the nine hadith collections and the eight tafsirs keep
  their current section-by-section and surah-by-surah loading. Confirm later
  whether they should get the same treatment.

Everything else was confirmed by the developer on 2026-12-01 before
implementation: details page first when a book is tapped, "قراءة" reads online
without saving, the reading position stores the last section and scroll
offset, and the 15 MB confirmation stays on the download action. The Goal,
scope, platforms, library settings, and the book-cover design were confirmed
earlier (locally drawn covers, a dedicated category color palette, a
three-column grid, and a recent-books row on the home).
