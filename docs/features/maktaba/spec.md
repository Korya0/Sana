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
- [ ] The total-books card has a close action that removes it permanently;
      there is no way to restore it from the settings screen.
- [ ] The home screen shows one card per category with its book count and icon.
- [ ] The available categories are tafsir, hadith, fiqh, aqeedah, seerah,
      tarajim, history, language, adab, akhlaq, and turath.
- [ ] Tapping a category opens its books list.
- [ ] When at least one book has been read, the home shows a "متابعة القراءة"
      section with the cover cards of the most recently read books, above the
      category cards.
- [ ] The recent row refreshes in place when the user returns to the home, so a
      just-read book appears without reopening the library or flashing a loader.
- [ ] The recent-books section stays hidden until a book has been read.
- [ ] The recent row shows at most ten covers (`AppConstants.maktabaRecentBooksLimit`)
      and scrolls horizontally.
- [ ] Tapping a recent cover card opens that book — its details page for
      OpenITI books.
- [ ] The app bar has a search action that opens the global book search.
- [ ] The app bar has a settings action that opens the library settings.
---

### My books

- [ ] The home shows a "كتبي" card that opens the downloaded books.
- [ ] The screen lists every downloaded book as a cover card, newest first.
- [ ] The list shows the number of downloaded books.
- [ ] With no download, the screen explains how a book gets here.
- [ ] Opening a book from the list and returning refreshes the list.
- [ ] The screen never shows a loading view, and a refresh keeps the current
      list on screen until the new one arrives.
- [ ] The list is in place on the first frame when the local index is already
      loaded this session, so entering «كتبي» never flashes an empty screen.
- [ ] Deleting a download or clearing the cache removes the book from the list.

---

## Part 2: Browsing a category

### Books list

- [ ] The books list shows the category title and the number of matching books.
- [ ] Each book appears as a leather-bound cover card with a gold double
      frame: the category name in a rounded chip and the category icon in a gold
      badge along the top, then a centred title, a gold hairline, the author and
      the author's death year (or the file size) at the bottom.
- [ ] Every category tints the shared leather base with its own cover color
      from a dedicated palette, over a subtle gold geometric pattern.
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
- [ ] A book already in the local index renders its title, author, saved state,
      and reading progress on the first frame, so the page opens without a
      loading flash, even for a saved book.
- [ ] When the book is not saved, the page offers "تحميل" and "قراءة".
- [ ] Tapping "قراءة" opens the reader immediately and reads the text online
      without saving it to the device.
- [ ] Tapping "تحميل" downloads the text and saves it on the device.
- [ ] Texts over 1 MB download in 1 MB parts, one part at a time; the parts are
      joined in order before saving, so no single request carries the whole book.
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
- [ ] Re-entering a book resumes at the page that contains the saved character
      offset, even after the font size or page size changes.
- [ ] The reader shows the text as cream paper pages on a warm desk, with a
      running header (section and book title) and an ornament divider.
- [ ] Every page is numbered in the footer as "current / total".
- [ ] The reader flips one paper page at a time horizontally, or stacks the
      same pages in a continuous vertical scroll; both modes paginate the same
      text and show the page number.
- [ ] The chosen reader mode is remembered and restored on the next open.
- [ ] The reader shows a section entry for every chapter that has a title.
- [ ] Selecting a section filters the passages to that chapter.
- [ ] Selecting "all" restores every passage.
- [ ] The user can search inside the book by word or phrase.
- [ ] Clearing the search restores the previous section view.
- [ ] The reader shows an info action with the book author, source, and
      license.
- [ ] Opening a saved book does not flash a loading view; opening it again in
      the same session restores the parsed text and saved position on the first
      frame, so the text is present immediately.
- [ ] A loading state only appears when the read genuinely takes time.
- [ ] Loading states use shimmering skeletons that mirror the page layout, not
      a spinner.
- [ ] The reader shows loading and error states, and retrying a failed download
      works.

### Hadith reader

- [ ] A hadith book opens on its first section, or on the last read section
      when one was saved.
- [ ] Opening a hadith section reads it online; the reader never saves the
      collection on the device by itself, and only an explicit download does.
- [ ] The reader shows a section picker with every section of the collection.
- [ ] Selecting a section shows that section's hadiths while keeping the
      current section on screen, without a loading view.
- [ ] Re-opening a hadith collection in the same session restores the last
      section's hadiths on the first frame, so the text is present immediately.
- [ ] Each hadith shows its circled number and, when present, its grade note,
      and the section uses the same paper pages, page numbers, and reader modes
      as the OpenITI reader.

---

## Part 4: Ayah-by-ayah tafsir

- [ ] Selecting one of the eight tafsirs opens the surah list.
- [ ] The surah list shows the surah name and its ayah count.
- [ ] Opening a surah shows every ayah, centred Quran text, and its tafsir as
      paper pages with page numbers and the same two reader modes.
- [ ] Opening a surah reads it online; the reader never saves the tafsir on
      the device by itself, and only an explicit download does.
- [ ] Re-entering a tafsir opens the last read surah at the page that contains
      its saved character offset.
- [ ] Re-entering a surah in the same session restores its ayah and tafsir
      text on the first frame; a skeleton only appears when it genuinely loads.
- [ ] An ayah without tafsir in the selected source shows a clear placeholder.
- [ ] The tafsir view shows loading and error states with retry.

---

## Part 5: Search

- [ ] The search screen has a field for a book title or author.
- [ ] Results appear for the whole index, capped at the first 200 matches.
- [ ] Each result appears as the same cover card used in the category grid.
- [ ] Opening an OpenITI result opens its details page; opening a hadith
      result opens the reader.
- [ ] The screen shows an empty state when nothing matches.
- [ ] The screen shows a guidance message before the first search.

---

## Part 6: Library settings

- [ ] The settings screen shows the downloaded-text size on the device.
- [ ] The user can clear all downloaded texts after a confirmation.
- [ ] The size returns to zero after clearing.
- [ ] The settings screen shows a reader font-size slider with a live preview.
- [ ] The screen opens straight into the form with the defaults and never shows
      a loading view or a loading skeleton.
- [ ] Moving the slider saves the size and reports a failed save.
- [ ] The reader uses the saved size for the book text.
- [ ] A size outside the bounds is clamped to the nearest bound.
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
- A separate night-mode setting for the library reader (the app theme covers
  it).
- The mirror and hide-Shia switches in the library settings: the stored values
  still apply, but the settings screen no longer exposes them.
- A Quran reader or Quran text search inside the library (the Quran already
  exists in Sana). Quran text is fetched only as supporting data for the
  ayah-by-ayah tafsir views.
- Bible and comparative-religion books.
- Editing or annotating book texts.
- Downloading the whole library in the background.
- Book covers fetched from the internet such as Google Books or Open Library
  (those sources cover almost none of this index, and covers must work offline;
  the developer chose covers drawn locally inside the app).
- Cover cards in the reader info sheet (covers are used in the category list,
  the search results and the home recent row).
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
