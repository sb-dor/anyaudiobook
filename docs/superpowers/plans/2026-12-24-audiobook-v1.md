# Anyaudiobook, first version: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a book file, pick a free voice, and listen on the device, with the text following sentence by sentence, saved places and notes, in every window size.

**Architecture:** A pure Dart package turns any book file into chapters, paragraphs and sentences, which are stored in drift. A worker isolate turns one sentence at a time into a WAV file with `sherpa_onnx`; a narrator object keeps a few sentences ready and feeds the audio player. One app-wide `ListeningBloc` maps the narrator to the player screen, the small bar and the lock screen.

**Tech Stack:** Flutter 3.50.2, bloc, drift, `sherpa_onnx`, `just_audio`, `audio_service`, `background_downloader`, `pdfrx`, `file_selector`, `archive`, `xml`, `html`.

**Spec:** `docs/superpowers/specs/2026-12-24-audiobook-v1-design.md`. Screens: https://claude.ai/artifact/PQkvjdPTaBwWjGzmdWiHMx

## Global Constraints

- Read the files of `docs/rules/` named in the task before writing code. Tests first.
- Versions, checked on pub.dev 2026-12-24, added with `flutter pub add` in the task that first needs them: `sherpa_onnx` 2.0.4 (never below 2.0.0), `just_audio` 0.10.6, `audio_service` 0.18.19, `audio_session` 0.2.4, `background_downloader` 9.8.1, `pdfrx` 3.8.2, `file_selector` 1.1.0, `archive` 4.8.0, `xml` 7.2.0, `html` 0.15.8, `enough_convert` 1.7.1, `crypto` 3.0.8, `clock` 1.1.3; dev: `mocktail` 1.0.5, `fake_async` 1.3.3. `pdfrx` runs a build hook: read it before adding (`docs/rules/package-freshness.md`).
- Platforms: Android, iOS 15+, macOS. Windows, Linux and web are not built or tested.
- Every visible string is in `intl_en.arb` and `intl_ru.arb`. The English wording is the screens'; then run `make l10n`.
- Book text, titles, file names and notes never go into a log, an error message or an analytics event. No analytics events in this version.
- No device names or orientation in layout code: only the window size and `MediaQuery.displayFeatures`.
- Time through `clock.now()`. No real waiting in tests.
- Colours only through `context.colors`; no colour literals outside `packages/ui`.
- **Commits:** often: at every "Commit" step, and in between whenever the tests are green. Commit by path, on the current feature branch, message in the form `feat: …`, `test: …`, `docs: …`, ending with the co-author line of the session. Never push unless the owner asks.
- Before every commit: `make format`, `flutter analyze --no-pub` with no issues, and the tests of what was touched.
- A task that changes what users see adds a line to `CHANGELOG.md` under `[Unreleased]`.

**Needs the owner:** a yes to download the voice files (145 MB, huggingface.co, exact links in the spec) to this computer; a yes to download the fonts Onest and Literata (Google Fonts, under 2 MB); an iPhone and, if there is one, a mid-range Android phone plugged in for Task 1 and Task 17; listening to the 20 samples and naming the ten voices.

## Review Focus

1. **Ten quick taps on Next** while sentences are still being prepared: only the last sentence is spoken, nothing in between is heard. (Task 11)
2. **The app is killed, or the disk fills, while a book is being saved:** the library shows either the whole book or nothing. (Task 7)
3. **Too little free space for the voices:** the download stops with a message that says 145 MB is needed, and "Try again" carries on from the files already checked. (Task 9)
4. **Folding, unfolding or rotating while listening or writing a note:** the voice does not stop, the sentence stays in view, the typed note stays. (Task 14, Task 16)
5. **One enormous paragraph with no full stops** (a badly made TXT): it is cut into sentences of at most 300 characters and the screen scrolls smoothly. (Task 4, Task 13)

## File Structure

```
packages/book_reader/lib/src/     pure Dart: file bytes -> BookText
  book_text.dart  book_problem.dart  book_format.dart  sentences.dart  language.dart
  txt_book.dart  fb2_book.dart  epub_book.dart  docx_book.dart  pdf_book.dart  read_book.dart
packages/database/lib/src/        books, chapters, sentences, notes, saved places tables
packages/ui/lib/src/              theme colours and fonts; components: buttons, book cover, segmented switch
lib/_core/navigation/             app_navigator.dart, app_pages.dart
lib/_core/layout/                 window_class.dart, listening_layout.dart
lib/_core/isolate/                isolate_worker.dart (from docs/rules/isolates.md)
lib/settings/                     theme, reading size, speed, default voice
lib/home/widgets/                 tabs shell, small player bar
lib/library/  book_adding/  book_deletion/
lib/voices/   voice_download/
lib/narration/data/               speech_maker, audio_output, media_controls, book_narrator
lib/listening/                    ListeningBloc and the player screen in every layout
lib/notes/  note_editing/  note_deletion/  saved_places/
docs/                             voice-test.md, listening.md, book-reading.md
```

Tasks run in order. Each ends with an app that builds and passes its tests.

---

### Task 1: Prove the voice on a real phone

Throwaway app, outside the repository. What stays is the result and the samples. **The other tasks do not wait for the phone run (owner, 2026-12-24); it must pass before a release.**

**Files:**
- Create: `docs/voice-test.md`, `assets/voice_samples/{0..9}_{en,ru}.m4a`, `assets/licenses/supertonic-openrail-m.txt`
- Modify: `pubspec.yaml` (assets)

**Interfaces:**
- Produces: the confirmed engine settings (steps, threads, sample rate), voice index to name table, 20 samples named `<index>_<en|ru>.m4a`.

- [ ] **Step 1:** Ask the owner for the voice download, then fetch the seven files of the spec's table and compare every size and SHA-256.
- [ ] **Step 2:** In the scratchpad, make a Flutter app `voice_test` (macOS, iOS, Android) with `sherpa_onnx`, `just_audio` and `audio_service`. One screen: Start, current average, slowest sentence, time to first sound (whole sentence, and with the spec's short beginning). In a worker isolate it calls `initBindings()`, makes one `OfflineTts` and speaks a 200-sentence public-domain text (100 English, 100 Russian) with:

```dart
OfflineTtsGenerationConfig(sid: voice, speed: 1, numSteps: 5, extra: {'lang': language});
```

Each sentence goes to a WAV and is played in order while the next ones are made, so background limits are really tested.
- [ ] **Step 3:** Run on macOS first, then `flutter run --release` on the phone. Record for English and Russian: seconds of work ÷ seconds of sound (average, slowest), first sound after Play, memory, and 10 minutes with the screen off.
Expected: average ≤ 0.4, first sound ≤ 2 s with the short beginning, no gap and no kill with the screen off. With only one kind of phone at hand, note the other as still to be measured.
- [ ] **Step 4:** If it misses, try 3 steps, then 2 threads against 4, and record each. Still missing: stop and bring the numbers to the owner with Piper as the alternative.
- [ ] **Step 5:** Make the 20 samples on macOS ("Hello, I'm {name}. Shall we open a book?" / "Привет, я {имя}. Откроем книгу?"), convert with `afconvert -f m4af -d aac -b 48000`. The owner listens, says whether both languages sound right, and settles the names.
Expected: all 20 files together under 1 MB.
- [ ] **Step 6:** Write `docs/voice-test.md`: devices, numbers, settings chosen, name table, what surprised. Declare the samples and licence as assets.
- [ ] **Step 7: Commit** `docs: record the voice test and add the voice samples`

### Task 2: The look and the window rules

**Rules:** widgets (Adaptive and responsive, Themes, Components), configuration (Assets and fonts).

**Files:**
- Modify: `packages/ui/lib/src/theme/theme.dart`, `packages/ui/lib/src/theme/extensions/colors.dart`, `packages/ui/pubspec.yaml`, `lib/initialization/widget/app.dart`
- Create: `packages/ui/fonts/`, `packages/ui/lib/src/components/{ui_button,book_cover,segmented_switch}.dart`, `lib/_core/layout/window_class.dart`, `lib/_core/layout/listening_layout.dart`
- Test: `packages/ui/test/theme_test.dart`, `test/_core/layout/listening_layout_test.dart`

**Interfaces:**
- Produces: `AppColors` with `background, surface, ink, muted, line, voice, spokenBackground, spokenInk, noteBackground, noteInk` (spec's Look table); `context.colors`; fonts `Onest` and `Literata`; `UiButton.primary/secondary/icon`, `BookCover({title, colorIndex, progress})`, `SegmentedSwitch<T>`; and

```dart
enum ListeningPanes { textOnly, textAndPane, chaptersTextNotes, foldAcross }
enum ControlsPlace { bottom, rightEdge }
enum TabsPlace { bottom, rightEdge, leftRail }

final class ListeningLayout {
  static ListeningLayout of(Size window, {List<DisplayFeature> features = const []});
  final ListeningPanes panes;
  final ControlsPlace controls;
  final TabsPlace tabs;
  final Rect? fold; // the half-open or separating fold, null without one
}
```

- [ ] **Step 1: Write the failing layout test**, one case per approved size:

```dart
for (final (size, panes, controls, tabs) in <(Size, ListeningPanes, ControlsPlace, TabsPlace)>[
  (const Size(360, 640), textOnly, bottom, TabsPlace.bottom),
  (const Size(390, 844), textOnly, bottom, TabsPlace.bottom),
  (const Size(466, 678), textOnly, rightEdge, TabsPlace.rightEdge), // Duo closed
  (const Size(844, 390), textOnly, rightEdge, TabsPlace.rightEdge),
  (const Size(951, 669), textAndPane, rightEdge, TabsPlace.rightEdge), // Duo open
  (const Size(669, 951), textOnly, bottom, TabsPlace.leftRail),
  (const Size(832, 750), textAndPane, bottom, TabsPlace.leftRail),
  (const Size(820, 1180), textOnly, bottom, TabsPlace.leftRail),
  (const Size(1180, 820), chaptersTextNotes, bottom, TabsPlace.leftRail),
  (const Size(1440, 900), chaptersTextNotes, bottom, TabsPlace.leftRail),
]) {
  test('$size', () {
    final layout = ListeningLayout.of(size);
    expect((layout.panes, layout.controls, layout.tabs), (panes, controls, tabs));
  });
}
```

Plus: `Size(411, 960)` with a half-open fold `Rect.fromLTWH(0, 480, 411, 0)` gives `foldAcross`; the same fold with posture flat gives `textOnly`; a vertical half-open fold gives `textAndPane` with `fold` set at 832×750 and also at 700×840; a vertical flat fold at 700×840 gives `textOnly`.
- [ ] **Step 2:** Run `flutter test test/_core/layout`. Expected: FAIL, `ListeningLayout` not defined.
- [ ] **Step 3:** Implement `ListeningLayout.of` with the spec's thresholds as named constants, and `window_class.dart` from `docs/rules/widgets.md`.
- [ ] **Step 4:** Run it again. Expected: PASS.
- [ ] **Step 5: Write the failing theme test:** `AppColors.light.voice == const Color(0xFFFFE14D)`, `AppColors.dark.background == const Color(0xFF0F1214)`; `lerp(other, 1)` equals `other` for every field; ink on background, muted on background, and spoken ink on spoken background have a contrast of at least 4.5 in both themes.
- [ ] **Step 6:** Ask the owner for the font download. Implement the theme and the three components; set `theme`, `darkTheme` and a text scale clamp of 1 to 1.5 in `app.dart`. Run `cd packages/ui && flutter test`. Expected: PASS.
- [ ] **Step 7: Commit** twice: `feat: add the layout rules for every window size`, `feat: add colours, fonts and shared components`

### Task 3: Navigation, tabs and settings

**Rules:** navigation (all), bloc, repositories (Preference entries), dependencies.

**Files:**
- Create: `lib/_core/navigation/{app_navigator,app_pages}.dart`, `lib/home/widgets/{home_config_widget,home_tabs}.dart`, `lib/settings/{models/app_settings,data/settings_repository,bloc/settings_bloc}.dart`
- Modify: `lib/initialization/**`, `lib/home/widgets/home_screen.dart`, `test/widget_test.dart`
- Test: `test/home/home_tabs_test.dart`, `test/settings/settings_bloc_test.dart`

**Interfaces:**
- Consumes: `ListeningLayout`, theme.
- Produces: `AppNavigator` (code in `docs/rules/navigation.md`), sealed `AppPage`; app-wide `SettingsBloc` in `Dependencies`; `$disposeApp` closes what `Dependencies` owns;

```dart
enum ThemeChoice { system, light, dark }   // the app widget maps it to ThemeMode

final class AppSettings {
  final ThemeChoice theme;    // system
  final int readingSize;      // index into [17, 19, 21, 24, 28], default 1
  final double speed;         // one of 1, 1.25, 1.5, 2, 0.75
  final int defaultVoice;     // 0
  final bool voiceChosen;     // false until screen 1 is done
}
abstract interface class ISettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

// One event per setting, each applied to the settings in the state, so none undoes another.
sealed class SettingsEvent {
  const factory SettingsEvent.themeChanged(ThemeChoice theme);
  const factory SettingsEvent.readingSizeChanged(int readingSize);
  const factory SettingsEvent.speedChanged(double speed);
  const factory SettingsEvent.defaultVoiceChanged(int voice);
  const factory SettingsEvent.voiceChosen();
}
```

- [ ] **Step 1: Write the failing tests:** the three tabs sit at the bottom at 390×844, on the right at 466×678, on the left at 1180×820; switching a tab and back keeps the first tab's scroll offset; a stored `speed` of 9 loads as 1; a change emits `successful` with the new settings; two changes added without waiting both survive.
- [ ] **Step 2:** Run `flutter test test/home test/settings`. Expected: FAIL.
- [ ] **Step 3:** Implement. Tabs are nested `AppNavigator`s in an `IndexedStack`; the tab bar is one widget placed by `TabsPlace`.
- [ ] **Step 4:** Run again. Expected: PASS. Look at it on the iPhone Duo simulator, closed and open, with a screenshot of each.
- [ ] **Step 5: Commit** `feat: add tabs, navigation and settings`

### Task 4: Sentences and language

**Files:**
- Create: `packages/book_reader/` (workspace member; add it to the root `workspace:` and to `projectPackages`), `lib/src/{book_text,sentences,language}.dart`
- Test: `packages/book_reader/test/{sentences,language}_test.dart`

**Interfaces:**
- Produces:

```dart
final class BookText {
  final String title; final String? author; final String language; // engine code or 'na'
  final List<ChapterText> chapters;
}
final class ChapterText {
  final String title;
  final bool titleSpoken; // true: paragraphs.first is the title, as its only sentence
  final List<List<String>> paragraphs; // sentences
}
(String, String?) shortBeginning(String sentence); // spec's 30 to 80 character rule; null rest when short
List<String> splitSentences(String paragraph, {int limit = 300});
String detectLanguage(String sample, {String? declared});
const Set<String> speechLanguages; // the engine's 31 codes
```

- [ ] **Step 1: Write the failing tests:**

```dart
expect(splitSentences('Mr. Holmes sat. "Why?" he asked. I left.'),
    ['Mr. Holmes sat.', '"Why?" he asked.', 'I left.']);
expect(splitSentences('Он ушёл, т. е. сбежал. «Куда?» — спросил я.'),
    ['Он ушёл, т. е. сбежал.', '«Куда?» — спросил я.']);
expect(splitSentences('It cost 3.50 in 1887. J. H. Watson paid…'),
    ['It cost 3.50 in 1887.', 'J. H. Watson paid…']);
expect(splitSentences('  \n '), isEmpty);
final long = splitSentences(List.filled(400, 'слово').join(' ')); // no full stop at all
expect(long.every((s) => s.length <= 300), isTrue);
expect(long.join(' '), List.filled(400, 'слово').join(' '));
expect(splitSentences('a' * 1000).map((s) => s.length), [300, 300, 300, 100]);

expect(shortBeginning('I left.'), ('I left.', null));
expect(shortBeginning('When the long day was over at last, he sat down by the fire and read until midnight had passed.'),
    ('When the long day was over at last,', 'he sat down by the fire and read until midnight had passed.'));

expect(detectLanguage('Она сказала: нет.'), 'ru');
expect(detectLanguage('Вона сказала: ні, це її книга.'), 'uk');
expect(detectLanguage('She said no.', declared: 'en-GB'), 'en');
expect(detectLanguage('Elle a dit non.'), 'na');
expect(detectLanguage('x', declared: 'tlh'), 'na');
```

- [ ] **Step 2:** Run `cd packages/book_reader && dart test`. Expected: FAIL.
- [ ] **Step 3:** Implement. A sentence that starts in lower case after a closing quote stays with the one before. Never cut inside a surrogate pair.
- [ ] **Step 4:** Run again. Expected: PASS.
- [ ] **Step 5: Commit** `feat: split book text into sentences`

### Task 5: Read TXT, FB2, EPUB and DOCX

**Files:**
- Create: `packages/book_reader/lib/src/{book_problem,book_format,txt_book,fb2_book,epub_book,docx_book,read_book}.dart`
- Modify: `lib/_core/telemetry/expected_failure.dart`
- Test: `packages/book_reader/test/{format,txt,fb2,epub,docx}_test.dart`, with files built in memory by `test/book_files.dart`

**Interfaces:**
- Consumes: Task 4.
- Produces:

```dart
enum BookFormat { epub, fb2, docx, txt, pdf }
enum BookProblem { photosOfPages, locked, unknownKind, damaged, noText }
final class BookProblemException implements Exception { const BookProblemException(this.problem); final BookProblem problem; }
BookFormat bookFormat(Uint8List head, String extension);          // throws unknownKind
BookText readBook(Uint8List bytes, BookFormat format, {required String fileName}); // not pdf
```

- [ ] **Step 1: Write the failing tests** (each file built in the test):
  - Format: an EPUB named `.txt` is `epub`; `%PDF-` is `pdf`; a MOBI header (`BOOKMOBI` at 60) and random bytes named `.xyz` throw `unknownKind`; a zip with one `.fb2` inside is `fb2`.
  - TXT: UTF-8, UTF-16LE with a mark, and Windows-1251 of `Глава 1\n\nОн ушёл.` all give one chapter "Глава 1" whose sentences are "Глава 1" (spoken title) and "Он ушёл."; no blank lines makes every line a paragraph; the title is the file name without its extension.
  - FB2: title, author "Антон Чехов", language `ru`, two sections give two titled chapters, `encoding="windows-1251"` is honoured, notes in `<body name="notes">` are left out.
  - EPUB: chapters named by EPUB 3 `nav` and by EPUB 2 `ncx`; a spine without either still gives chapters; several table entries in one file split at their anchors; `<script>` and `<style>` text never appears; encryption of a font only is fine, encryption of a chapter throws `locked`.
  - DOCX: two Heading 1 give two chapters; none gives one chapter; runs inside a paragraph join without added spaces.
  - Titles, in every format: a title from the file is spoken once, also when the text repeats it; a file name or "Part 1" is not spoken.
  - All: a cut-off zip throws `damaged`; a book with only spaces throws `noText`; a single chapter of 4,500 sentences becomes "Part 1" to "Part 3" ("Часть" for `ru`), cut at paragraph ends.
- [ ] **Step 2:** Run `dart test`. Expected: FAIL.
- [ ] **Step 3:** Implement one format at a time with `archive`, `xml`, `html` and `enough_convert`, committing after each turns green. Any `FormatException`, `XmlException` or archive error leaves `readBook` as `damaged`. Add `BookProblemException` to `isExpectedFailure`.
- [ ] **Step 4:** Run again. Expected: PASS.
- [ ] **Step 5: Commit** per format: `feat: read EPUB books`, and so on.

### Task 6: Read PDF

**Files:**
- Create: `packages/book_reader/lib/src/pdf_book.dart`, `lib/book_adding/data/pdf_text_source.dart`
- Test: `packages/book_reader/test/pdf_book_test.dart`, `integration_test/pdf_text_test.dart` with `integration_test/pdf_files.dart` (writes a small PDF as text)

**Interfaces:**
- Produces:

```dart
final class PdfLine { final String text; final double left, top, height; }       // page coordinates, top down
final class PdfPageLines { final double width, height; final List<PdfLine> lines; }
final class PdfOutlineEntry { final String title; final int page; }              // from 0
BookText pdfBook(List<PdfPageLines> pages, List<PdfOutlineEntry> outline, {required String fileName, String? title, String? author});
abstract interface class IPdfTextSource { Future<PdfContent> read(String path, {void Function(int page, int pages)? onPage}); }
```

- [ ] **Step 1: Write the failing `pdfBook` tests:** `['He was re-', 'markable. Yes.']` gives sentences `He was remarkable.` and `Yes.`; a paragraph starts after a gap over 1.5 line heights or at an indented line; a paragraph that crosses a page stays whole; the header "SHERLOCK HOLMES" and page numbers on 8 of 10 pages are gone; the outline gives chapters; without one, one chapter; 10 pages with 5 letters each throw `photosOfPages`.
- [ ] **Step 2:** Run `dart test`. Expected: FAIL. Implement. Expected: PASS. **Commit** `feat: turn PDF pages into paragraphs`
- [ ] **Step 3: Write the failing integration test:** a two-page PDF gives its lines in reading order; a password-protected one throws `locked`; `onPage` counts up to 2.
- [ ] **Step 4:** Implement `PdfTextSource` with `pdfrx` (`PdfDocument.openFile`, `loadStructuredText`, `loadOutline`; `PdfPasswordException` becomes `locked`), disposing the document in `finally`.
Run: `flutter test integration_test/pdf_text_test.dart -d macos`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: read PDF books`

### Task 7: Store books

**Rules:** repositories (Local storage, Drift migration), testing (Drift), generated-files.

**Files:**
- Create: `packages/database/lib/src/{books,chapters,sentences,notes,saved_places}_table.dart`, `packages/database/build.yaml`, `lib/book_adding/data/book_adding_repository.dart`
- Modify: `packages/database/lib/src/database.dart`, `packages/database/README.md`, `lib/initialization/**` (open and close `AppDatabase`)
- Test: `packages/database/test/database_test.dart`, `test/book_adding/book_adding_repository_test.dart`

**Interfaces:**
- Produces the tables below (schema version stays 1: nothing has shipped), foreign keys on, everything of a book deleted with it:

| Table | Columns |
|---|---|
| books | id, title, author?, language, format, source_hash unique, voice?, color_index, sentence_count, current_sentence (0), finished (false), added_at, opened_at? |
| chapters | book_id, position, title, title_spoken, first_sentence, sentence_count; key (book_id, position) |
| sentences | book_id, position, chapter, paragraph, content; key (book_id, position) |
| notes | id, book_id, sentence, quote, content, created_at, updated_at |
| saved_places | book_id, sentence, quote, created_at; key (book_id, sentence) |

```dart
final class PreparedBook { final BookText text; final String sourceHash; final BookFormat format; }
abstract interface class IBookAddingRepository {
  Stream<BookAddingProgress> prepare(String path, {required String fileName}); // reading(done, total) … ready(PreparedBook) | alreadyAdded(bookId)
  Future<int> save(PreparedBook book, {required String title, required String? author, required String language, required int? voice});
}
```

- [ ] **Step 1: Write the failing tests:** saving a two-chapter book numbers sentences 0 to n across chapters and sets `first_sentence`; the same hash gives `alreadyAdded`; an insert that throws at the 700th sentence leaves `books`, `chapters` and `sentences` empty; deleting a book empties its notes and places; cancelling `prepare` ends its isolate.
- [ ] **Step 2:** Run `flutter test test/book_adding` and `cd packages/database && flutter test`. Expected: FAIL.
- [ ] **Step 3:** Implement. One transaction with batches. EPUB, FB2, DOCX and TXT are read in `isolateStream`; PDF text comes from `IPdfTextSource`, then `pdfBook` runs in `Isolate.run`. Run `make generate`.
- [ ] **Step 4:** Run again. Expected: PASS.
- [ ] **Step 5: Commit** `feat: store books, chapters and sentences`

### Task 8: Library, adding and deleting a book

**Rules:** architecture (list, creation, deletion features), bloc, widgets (Scrolling), localization.

**Files:**
- Create: `lib/library/**`, `lib/book_adding/{bloc,widgets}/**`, `lib/book_details/**`, `lib/book_deletion/**`
- Modify: `macos/Runner/*.entitlements` (user-selected read-only), `app_pages.dart`, both `.arb`
- Test: `test/library/`, `test/book_adding/`, `test/book_details/`, `test/book_deletion/`

**Interfaces:**
- Produces: `LibraryBook {id, title, author, colorIndex, chapter, chapterCount, currentQuote, chapterProgress, finished, openedAt}`; `ILibraryRepository.watchBooks()`; `BookAddingBloc` (droppable; `pick`, `cancel`, `save`); `IBookFilePicker.pick() -> Future<PickedBook?>` over `file_selector`; `BookFields` (title, author, language, chapters to look at, voice), shared by `BookAddingPage` and `BookDetailsPage(bookId)`; `IBookDetailsRepository.save(int id, {title, author, language, voice})`; `BookProblemPage(BookProblem)`. "Start listening" pushes `ListeningPage(bookId, play: true)`, a placeholder until Task 13.

- [ ] **Step 1: Write the failing bloc and repository tests:** picking emits `processing` with 3 of 10, then `successful` with the prepared book; closing the picker changes nothing; each `BookProblem` arrives as `error` and in the data; cancel returns to `idle` and saves nothing; books come ordered by last opened, never-opened ones by added.
- [ ] **Step 2: Write the failing widget tests:** empty library shows "Open a book from this phone"; the Continue card shows the stopped sentence; "Chapter 21 of 34", "Not started", "Finished"; each problem shows its heading from the spec; changing the language to Русский is what gets saved, when adding and from "Book details"; tapping Chapters lists the titles; deleting asks first, naming notes. Each at 360×640 and 951×669, English and Russian, with text scale 1.5 and no overflow.
- [ ] **Step 3:** Run `flutter test test/library test/book_adding test/book_details test/book_deletion`. Expected: FAIL. Implement screens 3, 4, 5, 11 and the wide libraries. Expected: PASS.
- [ ] **Step 4:** On the iOS simulator and the Android emulator, add one file of each format by hand. Expected: five books with the right titles.
- [ ] **Step 5: Commit** per feature: library, adding, details, deleting.

### Task 9: Download the voices

**Rules:** repositories (Cancelling, Streams), security.

**Files:**
- Create: `lib/voice_download/{models/voice_files,data/voice_download_repository,data/file_downloader,bloc/voice_download_bloc,widgets/**}.dart`, `android/app/src/main/res/xml/{backup_rules,data_extraction_rules}.xml`
- Modify: `AndroidManifest.xml`, `Config` (`VOICE_BASE_URL`), initialization
- Test: `test/voice_download/`

**Interfaces:**
- Produces: `const voiceFiles` (name, bytes, sha256 from the spec); app-wide `VoiceDownloadBloc` (`start`, `pause`, `resume`, `remove`) with data `VoicesOnDevice {missing, downloading(done, total), paused(done, total), ready(directory), failed(VoiceDownloadProblem)}`; `enum VoiceDownloadProblem { noSpace, noConnection, damaged }`;

```dart
abstract interface class IFileDownloader { // background_downloader behind it
  Stream<FileProgress> download(Uri from, {required String to}); // resumes a partial file
  Future<void> pause(); Future<void> resume(); Future<void> cancel();
}
abstract interface class IVoiceDownloadRepository {
  Future<String?> readyDirectory(); // null unless every file matches
  Stream<int> download();           // bytes done of 145,295,768
  Future<void> pause(); Future<void> resume(); Future<void> remove();
}
```

- [ ] **Step 1: Write the failing tests** with a fake downloader and small fake files: progress adds up over files; a file already checked is not fetched again after a restart; a wrong SHA-256 fetches that file once more, a second one gives `damaged`; "no space left" gives `noSpace` and `start` afterwards skips finished files; pause then resume keeps the count; `remove` deletes the folder and gives `missing`; a leftover partial file never counts as ready.
- [ ] **Step 2:** Run `flutter test test/voice_download`. Expected: FAIL. Implement; hash in `Isolate.run`; after the first full check, remember size and modified time so a normal start does not hash 145 MB again. Set `Config.excludeFromCloudBackup` on iOS and exclude `voices/` in both Android backup files. Expected: PASS.
- [ ] **Step 3:** Screen 2 and its widget tests: "58 of 145 MB", Pause/Resume, "Add a book" while downloading, the three problems in words with "Try again"; the one for `noSpace` says that 145 MB is needed.
- [ ] **Step 4:** On a device: start, switch to another app, cut the connection for 20 seconds, restore. Expected: finishes, all checksums match.
- [ ] **Step 5: Commit** `feat: download the voices`

### Task 10: Choose a voice

**Files:**
- Create: `lib/voices/{models/voice,widgets/**}.dart`, `lib/voices/data/sample_player.dart`
- Modify: `home_config_widget.dart` (first launch), licence registration in `lib/initialization/`
- Test: `test/voices/`, `test/home/first_launch_test.dart`

**Interfaces:**
- Consumes: samples and names (Task 1), `SettingsBloc`, `VoiceDownloadBloc`.
- Produces: `Voice {index, name(Localization)}`, `const voices` (ten); `ISamplePlayer.play(int voice, {required bool russian})`, `stop()`; `VoiceList({selected, onSelected})`, reused by the player's Voice sheet.

- [ ] **Step 1: Write the failing tests:** playing a second sample stops the first; the switch to Русский plays `3_ru.m4a`; choosing and downloading saves `defaultVoice` and `voiceChosen`; a first launch shows the choice, a second launch the library; the terms line opens the licence; Remove asks first and keeps books; the grid has two columns at 951×669.
- [ ] **Step 2:** Run `flutter test test/voices test/home`. Expected: FAIL. Implement screen 1, the Voices tab and the licence page entry (`LicenseRegistry`). Expected: PASS.
- [ ] **Step 3: Commit** `feat: choose and hear a voice`

### Task 11: The narrator

**Rules:** isolates (A worker isolate, Health and stopping), repositories (Releasing resources).

**Files:**
- Create: `lib/_core/isolate/isolate_worker.dart`, `lib/narration/data/{speech_maker,audio_output,book_narrator}.dart`
- Test: `test/narration/book_narrator_test.dart`, `integration_test/speech_maker_test.dart`

**Interfaces:**
- Produces:

```dart
final class SpokenAudio { final String path; final Duration length; }
abstract interface class ISpeechMaker {
  Future<SpokenAudio> speak(String text, {required int voice, required String language});
  Future<void> close();
}
abstract interface class IAudioOutput {
  Stream<int> get started;        // the sentence that now sounds
  Stream<void> get ranDry;        // the last queued sentence ended
  Stream<bool> get playing;       // false after a call or unplugged headphones
  Future<void> add(int sentence, SpokenAudio audio); // may come twice for one sentence: beginning, rest
  Future<void> clear(); Future<void> dropAfterCurrent();
  Future<void> play(); Future<void> pause(); Future<void> setSpeed(double speed);
}
enum NarrationStatus { paused, preparing, playing, finished, failed }
final class NarrationState { final int sentence; final NarrationStatus status; }
abstract interface class IBookNarrator {
  void useVoices(String? directory); // null: no voices on the device, play does nothing
  NarrationState get state;
  Stream<NarrationState> get states;
  Stream<(int sentence, Duration length)> get lengths; // for better time estimates
  void open({required List<String> sentences, required int at, required int voice, required String language, required double speed}); // paused
  void play(); void pause(); void jumpTo(int sentence);
  void setVoice(int voice); void setLanguage(String language); void setSpeed(double speed);
  void pauseAfterSentence();
  Future<void> close();
}
```

Commands return at once: preparing runs in the narrator's own loop, so a button never waits for a sentence.

- [ ] **Step 1: Write the failing tests** with a fake speech maker (completes on demand, 10 s of audio each) and a fake output, under `fakeAsync`:
  - Playing asks for sentence 0, then keeps 3 sentences and 30 seconds ahead, one at a time, and no more.
  - Ten `jumpTo` calls while sentence 0 is being made: when it completes, it is dropped; only the tenth target is queued and `started`.
  - `pause` during `preparing` shows `paused` at once, and the prepared audio does not start.
  - `jumpTo` keeps playing if playing, stays paused if paused; the paused target is prepared.
  - Play with nothing ready on a 200-character sentence asks for its short beginning, then the rest; `started` fires once. With the sentence already prepared it is never cut.
  - After `useVoices(null)` play stays `paused`; a new directory makes a new speech maker and closes the old one.
  - `setVoice` clears the queue and speaks the current sentence again; `setSpeed` makes nothing again.
  - The output runs dry before the next is ready: `preparing`, then `playing` by itself.
  - One sentence that fails is skipped; three in a row give `failed`, and `play` tries again from there.
  - `pauseAfterSentence` ends `paused` at the next sentence; at the last one `finished`; `play` after `finished` starts at 0.
  - Files more than 5 sentences behind are deleted; `close` deletes the rest.
- [ ] **Step 2:** Run `flutter test test/narration`. Expected: FAIL. Implement `BookNarrator` with a run number raised by every jump, voice change and close; a result from an older run is deleted, not queued. Expected: PASS. **Commit** `feat: keep sentences ready ahead of the voice`
- [ ] **Step 3: Write the failing integration test** for `SpeechMaker` (it uses the voices the macOS app downloaded in Task 9, and is skipped with a message when they are absent): an English and a Russian sentence give a WAV longer than 0.5 s; an empty model folder throws, and does not crash; `close` ends the isolate.
- [ ] **Step 4:** Implement `SpeechMaker` on `IsolateWorker`: `OfflineTts` is made, used and freed inside the isolate; settings from `docs/voice-test.md`; it writes 16-bit WAV to the temporary folder and returns the path. Implement `AudioOutput` on `just_audio`'s playlist (`addAudioSource`, `removeAudioSourceRange`), mapping its index to sentences.
Run: `flutter test integration_test/speech_maker_test.dart -d macos`. Expected: PASS.
- [ ] **Step 5: Commit** `feat: speak sentences on the device`

### Task 12: Listening logic and the lock screen

**Rules:** bloc (Streams in a bloc, Testing), isolates (Android foreground services).

**Files:**
- Create: `lib/listening/{models/listening_book,data/listening_repository,bloc/listening_bloc}.dart`, `lib/narration/data/media_controls.dart`
- Modify: `AndroidManifest.xml` (service, receiver, three permissions from `audio_service`'s README), `MainActivity.kt` (extends `AudioServiceActivity`), `ios/Runner/Info.plist` (`UIBackgroundModes` audio), initialization
- Test: `test/listening/{listening_book,listening_bloc}_test.dart`

**Interfaces:**
- Produces:

```dart
final class ListeningBook {
  final int id; final String title, language; final int voice;
  final List<BookChapter> chapters; final List<BookSentence> sentences;
  int nextParagraph(int from); int previousParagraph(int from); // spec's rule; ends stay put
  int chapterOf(int sentence);
  ({Duration heard, Duration left}) chapterTime(int sentence, {required double speed, required double lettersPerSecond});
}
sealed class SleepTimer {} // SleepAfter(Duration), SleepAtChapterEnd
abstract interface class IListeningRepository {
  Future<ListeningBook> open(int bookId);              // also sets opened_at
  Future<void> savePlace(int bookId, int sentence, {bool finished = false});
  Future<void> saveVoice(int bookId, int voice);
}
abstract interface class IMediaControls { // audio_service behind it
  Stream<MediaButton> get buttons; // play, pause, next, previous
  Future<void> show({required String title, required String chapter, required bool playing});
  Future<void> hide();
}
```

`ListeningBloc`, app-wide. Events: open(bookId, {sentence, play}), play, pause, nextSentence, previousSentence, nextParagraph, previousParagraph, jumpTo, speedChanged, voiceChanged, languageChanged, voicesChanged(directory?), sleepTimerSet, close, and private ones for the three streams. Data: book, sentence, status, speed, sleepTimer. The home config widget passes on what other blocs know: the voice folder from `VoiceDownloadBloc`, speed to and from `SettingsBloc`, the language after "Book details".

- [ ] **Step 1: Write the failing `ListeningBook` tests** on a book with paragraphs starting at 0, 5, 7 and 9: from 6 `previousParagraph` is 5, from 5 it is 0, from 0 it is 0; `nextParagraph` from 5 is 7, from 9 is 9; at speed 2 `left` is half of that at speed 1.
- [ ] **Step 2: Write the failing bloc tests** with a fake narrator: a new sentence saves the place; opening shows the saved sentence, paused; the last sentence ends `finished` and saves it; a lock-screen Next moves one sentence; a 15-minute timer does not run while paused and then calls `pauseAfterSentence` once; "This chapter" calls it when the chapter's last sentence starts; opening a second book closes the first with its place saved; deleting the open book, or removing the voices, stops the sound at once; `close()` cancels all streams.
- [ ] **Step 3:** Run `flutter test test/listening`. Expected: FAIL. Implement. Expected: PASS.
- [ ] **Step 4:** Give the placeholder `ListeningPage` a plain Play button. On a device: play, lock, use the lock-screen buttons, unplug headphones, take a call. The audio session is set up as speech (`audio_session`). Expected: as in the spec's "Outside the app".
- [ ] **Step 5: Commit** `feat: play books with the screen off`

### Task 13: The player on phones

**Rules:** widgets (Performance, Scrolling, Focus), localization.

**Files:**
- Create: `lib/listening/widgets/{listening_config_widget,listening_screen,book_text_view,sentence_controls,listening_tools,chapter_time_bar,reading_look_sheet,sleep_timer_sheet,voice_sheet,small_player_bar}.dart`
- Test: `test/listening/widgets/`

**Interfaces:**
- Consumes: `ListeningBloc`, `VoiceList`, `SettingsBloc`.
- Produces: `BookTextView({book, sentence, noted, onSentenceTap})`, `SentenceControls({direction, large})`, `ListeningTools({direction})`: the same three widgets in every layout.

- [ ] **Step 1: Write the failing widget tests:** the current sentence has `spokenBackground`, a spoken chapter title too; `preparing` for over 0.3 s shows the ring and Pause still works; tapping another sentence jumps; next and previous for both sizes send their events; a new sentence scrolls it into the upper third; after a scroll by hand it stays put and "Back to the voice" appears; speed cycles 1, 1.25, 1.5, 2, 0.75; the time bar reads "4 min" and "51 min left"; without voices the download stands in place of the buttons; a paragraph of 3,000 sentences scrolls with only the visible lines built; every button has a label for screen readers and is at least 48×48; no overflow at 360×640 with text scale 1.5 in Russian.
- [ ] **Step 2:** Run `flutter test test/listening/widgets`. Expected: FAIL. Implement screens 6 and 10, the "Aa" and Voice sheets, and the small bar. The list is lazy, by paragraph, with paragraphs over 40 sentences split into rows; only the sentence that changed rebuilds. Expected: PASS.
- [ ] **Step 3:** In profile mode on a phone, listen and scroll for a minute. Expected: no frame over 16 ms from the text view.
- [ ] **Step 4: Commit** `feat: follow the voice in the text`

### Task 14: The player on every other screen

**Files:**
- Create: `lib/listening/widgets/{listening_layout_view,chapters_pane,notes_pane}.dart`
- Test: `test/listening/widgets/listening_layout_view_test.dart`, `integration_test/resize_test.dart`

**Interfaces:**
- Consumes: `ListeningLayout`, the widgets of Task 13.
- Produces: `ListeningLayoutView`, which only arranges; `ChaptersPane`; `NotesPane` (empty until Task 16). On macOS, `Shortcuts` for Space, arrows, Shift with arrows.

- [ ] **Step 1: Write the failing tests** at the ten sizes of Task 2 and the two folds: where controls and panes are; no overflow at text scale 1 and 1.5; with a fold, no text or button crosses `layout.fold`; going 951×669 to 466×678 and back while playing keeps the same `BookTextView` state, sends no event to the bloc and leaves the current sentence visible; Space pauses on macOS, but types a space in a text field.
- [ ] **Step 2:** Run `flutter test test/listening`. Expected: FAIL. Implement; `BookTextView` keeps its state across layouts through one `GlobalKey` in the screen's state. Expected: PASS.
- [ ] **Step 3:** Screenshots from the simulators next to the approved screens: iPhone Duo closed, open and half open; iPad both ways; Android emulator with a foldable profile, flat and half open; macOS dark. Fix what differs.
- [ ] **Step 4: Commit** `feat: lay the player out for foldables, tablets and computers`

### Task 15: Chapters and saved places

**Files:**
- Create: `lib/saved_places/{models/saved_place,data/saved_places_repository,bloc/saved_places_bloc,widgets/**}.dart`
- Modify: `chapters_pane.dart`, `listening_tools.dart`
- Test: `test/saved_places/`

**Interfaces:**
- Produces: `ISavedPlacesRepository.watch(int bookId) -> Stream<List<SavedPlace>>`, `toggle(int bookId, int sentence)`; `SavedPlace {sentence, quote, chapter, createdAt}`.

- [ ] **Step 1: Write the failing tests:** saving twice on one sentence removes the mark; the button reads "Saved" on a marked sentence; places are in book order; tapping one, or a chapter, jumps there; the current chapter is marked; the sheet closes after a jump on a phone, the pane stays on a tablet.
- [ ] **Step 2:** Run `flutter test test/saved_places`. Expected: FAIL. Implement screen 8. Expected: PASS.
- [ ] **Step 3: Commit** `feat: save places in a book`

### Task 16: Notes

**Rules:** architecture (creation and deletion features), widgets (Forms, Restoring what the user typed).

**Files:**
- Create: `lib/notes/**`, `lib/note_editing/**`, `lib/note_deletion/**`
- Modify: `notes_pane.dart`, `listening_screen.dart`
- Test: `test/notes/`, `test/note_editing/`, `test/note_deletion/`

**Interfaces:**
- Produces: `BookNote {id, bookId, bookTitle, sentence, quote, content, chapter}`; `INotesRepository.watchAll()`, `watchBook(int bookId)`; `INoteEditingRepository.save({int? id, required int bookId, required int sentence, required String content})`; `NoteEditingSheet`.

- [ ] **Step 1: Write the failing tests:** opening the note pauses, saving and closing resume only if it was playing; Save is off for empty or blank text and over 5,000 characters; the note keeps the sentence of the moment it was opened; typed text survives 466×678 to 951×669 and back, and a failed save; notes are grouped by book in book order; "Play from here" opens the book at that sentence and plays; a noted sentence has the blue marker, and yellow while it is spoken; deleting asks first; at 1180×820 list and note stand side by side.
- [ ] **Step 2:** Run `flutter test test/notes test/note_editing test/note_deletion`. Expected: FAIL. Implement screens 7 and 9 and the wide Notes. Expected: PASS.
- [ ] **Step 3: Commit** per feature.

### Task 17: The whole app on real devices

**Files:**
- Create: `integration_test/first_book_test.dart`, `docs/listening.md`, `docs/book-reading.md`, `README.md` section
- Modify: `AGENTS.md` (table of docs), `CHANGELOG.md`, app name in the platform files

- [ ] **Step 1: Write the integration test** with real voices: first launch, choose a voice, add a two-chapter TXT, listen for three sentences, jump a paragraph, write a note, close and reopen. Expected: the same sentence, one note.
Run: `flutter test integration_test/first_book_test.dart -d macos`, then on the iPhone Duo simulator and the Android emulator. Expected: PASS.
- [ ] **Step 2:** Walk the design's Goals and Anti-goals on a real phone in a release build: a whole chapter with the screen off, VoiceOver through the player, airplane mode after the download, 2× speed for 10 minutes. Write the results into `docs/listening.md`.
- [ ] **Step 3:** Search a full log of that session for the book's title, a sentence and the note's text. Expected: none found.
- [ ] **Step 4:** Write the two docs: how the narrator, output and bloc work together and why commands never wait; what each format reader does and does not do. Add them to `AGENTS.md`. Set the app's shown name to "Anyaudiobook".
- [ ] **Step 5:** Run `make ci`. Expected: all green.
- [ ] **Step 6: Commit** `docs: describe listening and book reading`, `test: cover the first book from start to finish`

## Before a store release (not in this plan)

Have the voice licence reading checked, replace the debug signing key on Android, and add an app icon and store texts.
