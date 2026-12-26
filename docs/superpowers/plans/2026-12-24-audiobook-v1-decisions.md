# Decisions made while building version 1

Decided while the plan was carried out, where the design and the plan left something open. Each can be changed;
the last column says what it costs if it was wrong. The numbers are in the order the decisions were made.
Numbers 5 and 29 are the owner's own.

## What a listener can notice

| No. | Decision | If it was wrong |
|---|---|---|
| 1 | The app's two fonts are taken from the `ui` package | Another font shows; quick to fix |
| 10 | With a fold across the window, the tabs stand at the bottom | One line |
| 15 | Lines of a TXT file are joined only when the file looks hard-wrapped | Some odd TXT files get short or long paragraphs |
| 16 | A DOCX with a password is told as locked | Nothing |
| 17 | A PDF that opens without a password is read, even when its "no copying" flag is set | One check to add |
| 18 | Footnotes of a PDF are read, after the paragraph they interrupt | A note is heard inside the story; they can be left out |
| 19 | A heading that repeats the chapter's title is not read twice | A heading is heard twice, or missing |
| 21 | After a large first letter, the letter is joined to the word unless the book shows otherwise | One odd word in a very short text |
| 22 | The size of a PDF's type is worked out from its letters | Some extra code |
| 24 | The app says "this phone", "this tablet" or "this Mac", as fits | Two texts |
| 26 | The iPhone Duo's side strip follows our own rule, without Apple's guide | One part to adjust |
| 28 | Books show no "⋮" button; the menu opens by a long press or a Control-click. **The owner decided otherwise on 2026-12-26: each book gets the button**, as drawn in `docs/design/library-book-menu.png`; not built yet | A small button on each book |
| 30 | The ten names of the voices are placeholders until the owner has listened | The 20 samples are made again with one command |
| 37 | After "Next" the voice waits 0.3 s, so that quick taps let nothing in between be heard | One number |
| 39 | One sentence may take up to 60 s to be made before the voice is started again | A hung voice is replaced later than it could be |
| 42 | The licences can be opened from the terms and from the Voices tab | One line more on an approved screen |
| 45 | Three sentences in a row that cannot be played stop the voice with a message | — (the design asks for it) |
| 48 | The same goes for files that the player takes and never plays | Small change |
| 50 | The sleep timer "end of sentence" reads the sentence to its end, also after a call or a change of voice; a jump or a pause forgets it | A repair between two parts |
| 55 | The chapter's progress bar is black; the yellow line is on the book's cover | One colour |
| 56 | "Next" goes on from the voice's place, also when the listener has scrolled away | Small change |
| 60, 71 | A tap on a far sentence does not flash the old place; the saved places in a wide window have their own heading | Small change |
| 64 | The Mac window cannot be smaller than 360 x 480 | One number |
| 66 | The buttons go under the text when half a window is too narrow for the side strip | Layout of small halves |
| 67 | On iOS all pieces of the voices are asked for when the app is left, so the download ends with the app closed | Up to 52 MB fetched twice for someone who closes or pauses it then; battery and mobile data are to be seen on a phone |
| 68 | The downloaded amount can go down after a pause on iOS, as that is the truth | One number |
| 69, 88 | "Not enough space" on iOS is worked out, since iOS does not say it. In a very rare case it can be wrong | A misleading message; "Try again" goes on from what has arrived |
| 70 | A wide window lists all saved places of the book under the notes | A choice by chapter |
| 73 | With a fold across, the row "Voice" can be out of sight until scrolled | The voice can be changed in the player too |
| 75 | One note for each sentence; "Note" on a sentence that has one opens it | A list of notes for a sentence, without a change of the database |
| 76 | Notes are edited with a tap on a phone, and with "Edit" on a tablet | Two buttons |
| 78 | A title that already says "Chapter 2" gets no second "Chapter" in front | One line |
| 80 | The cells of a table are read in order | A rule in three formats |
| 85 | Quitting the Mac app while typing a note loses those words without a question | A few typed words, on the Mac |

## Privacy and licences

| No. | Decision | If it was wrong |
|---|---|---|
| 7 | The licences of the fonts are shown in the app | — (the licence asks for it) |
| 44 | The voice engine can write a sentence into the device's own log, about once in 20 million. Accepted, as it stays on the device | One sentence of a book in a device log; the cure is our own build of the engine |
| 82 | On iOS, Apple writes the book's title into its own log, as it is shown on the lock screen | One setting that hides the title there |
| 86 | `lib/_core/utils/text_input_formatters/currency_input_formatter.dart`, unused and under CC BY-SA 4.0, came with the first commit. The owner had it deleted on 2026-12-26; the history still holds it | — |

## How the app is built

| No. | Decision | If it was wrong |
|---|---|---|
| 2 | One package is imported with a prefix, as two things are called `Config` | Nothing |
| 8 | The app's buttons use Material's inside | A small rework |
| 9 | Screen readers skip a book's cover, as the title stands beside it | Nothing |
| 11, 12 | The settings have their own type for the theme, and one event for each setting, so quick changes do not undo each other | Nothing |
| 20 | PDFs are read in a way that can be cancelled | One more kind of background job |
| 25 | Android has its own small file picker: the package loads whole books into memory and can end the app | About 100 lines of Kotlin to keep |
| 27 | The file picker tells of copying, and can be cancelled | Small change |
| 41 | The silent switch and the sound of samples are handled in one place with the player | Nothing |
| 47 | The app notices when the player stands still, and starts it again | About 40 lines |
| 49 | The app cannot be built for the web, which the design does not ask for | A web version needs work |
| 52 | The voices are downloaded in pieces of about 4 MB, so an interruption loses one piece at most | More code of our own |
| 54 | The player gets only the sentence that sounds and the next | If the phone is held up for a whole sentence, the voice waits |
| 57, 61, 62 | Faults found on the way were cured at once: the sentence out of view after unfolding, a pause of up to 1.5 s, a rare stop on Android | Nothing |
| 74 | The player's page keeps its own copy of the fold's measurements | A little double code |
| 53, 72, 77 | An Android crash after choosing a file was looked into; Flutter 3.50.4 cures it, and older than 3.50.3 is refused | About 20 file choices on an older phone will show it |
| 83, 87 | The start-to-finish test fetches the voices in a plain way; the real download is tried on devices by itself | One device run |

## How the work was done

These changed nothing in the app: 3, 4 (where the voice test was kept), 6 (who is named in the commits), 13, 14,
23, 32–36, 46, 58, 59, 65, 79, 81 (what was built at the same time, and joined how), 31 (one step moved to a later
one), 38, 40, 51, 63 (small points cured together with large ones), 43 (one decision for all half-open screens),
84 (which points the last round took). Number 5: the library was built before the phone test. Number 29: all
the rest as well; the phone test comes before a release.

## Left as they are

Small points that are known and were not cured.

**Books**
- PDF: with chapters of 3 to 4 pages, a chapter's title at the top of the pages can be read inside the text. Crooked
  scans get extra pauses. Old typefaces and large first letters can give an odd word.
- FB2 and EPUB: a broken file can mark text as a note by mistake. A very large EPUB page still reads hidden text. A
  table of contents that points into hidden text gives an empty title, or starts the chapter at the top of the page.
- A book in a language that the voices do not know is taken without a warning, and probably cannot be read aloud.
- The words for a chapter are only English and Russian, so "Chapter 5, Chapitre 3" can be heard.
- Japanese sentences get no short beginning, so the first sound comes later.

**Voice**
- On Android a sentence can be heard twice when a pause is taken back within 15 ms, and one sentence can be missed
  in the count after damaged sound files.
- At speeds other than 1, Apple devices pause for about 0.1 s between sentences.
- During a call on Android, a sample and "Play" within a few ms can both think they may sound.
- Just after another book is opened, the time left can be a little off.
- Android can write the path of a temporary sound file into its log. It names no book.

**Screens**
- On the closed iPhone Duo "Add to library" can be partly cut until scrolled.
- Very low windows: the question before deleting is up to 54 pixels too high with a long title and large text; a
  button can be below the edge after a failed save.
- Android: bar colours on version 13; covers end above the gesture bar on its side; an unfolded phone is called a
  tablet in split screen.
- Folds: the tab bar with a fold at the very edge, a few pixels in the side strip, an open dialog's margin, the
  licence page.
- A failed start has no "Try again"; opening the app again does the same.

**Code and tests**
- Settings are saved one by one, so a failure can save some of them.
- Two blocs keep a little data beside their states, against `docs/rules/bloc.md`.
- `make ci` rewrites `packages/telemetry/lib/src/telemetry_database.g.dart` (line breaks only), and `make format` skips
  `integration_test/`.
- `docs/rules/controllers.md` does not exist, but 27 lines in 11 files name it.
- Unused code of the template is still there, among it about 90 texts.

## Before a store release

- The owner's own Android signing key. An app given out with today's test key cannot be updated later without
  removing it, books and notes included.
- A test on real phones: a chapter with the screen off, calls, Bluetooth, the silent switch, a full disk, the download
  with the app closed, about 20 file choices on an older Android phone, and Android 7 to 9.
- The iPhone Duo with the start-to-finish test.
- The licence of the voices checked, an app icon, and store texts.
- `BYPASS_PERMISSION_IOSADDTOPHOTOLIBRARY=1` and `BYPASS_PERMISSION_IOSCHANGEPHOTOLIBRARY=1` for `background_downloader`,
  as the app never touches the photos.
- Before Firebase is connected: a question to the listener, and `hideDetails`. Nothing is sent today.
