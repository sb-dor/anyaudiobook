# Anyaudiobook, first version: design

Screens: https://claude.ai/artifact/PQkvjdPTaBwWjGzmdWiHMx (26 screens, approved 2026-12-24; private to the
project owner). Where this document and a screen differ, this document wins; the differences are
listed in "Changes from the approved screens".

**(call)** marks a decision made while writing this document, not one the owner stated.

## Intent

Take any book file you own, pick a voice, and listen. The voice runs on the device, so listening
needs no account, no internet and no payment, and the book never leaves the phone.

The owner asked for: any book format; free voices that can be heard before they are downloaded;
stop, next and previous by sentence and by paragraph; saved position; notes; everything local;
screens for simple phones, foldables, iPhone Duo and larger.

## Goals

1. From first launch to hearing your own book: choose a voice, download, add a file, listen.
2. The text follows the voice sentence by sentence, and every sentence is a place you can jump to.
3. Closing the app, a call, or falling asleep never loses the place.
4. The same functions in every window size and fold posture.

## Non-goals of this version

- Scanned PDFs (text recognition), copy-protected books, Kindle files (MOBI, AZW).
- Accounts, sync, cloud voices, sharing, exporting audio.
- Pictures, the grid of a table and footnote popups from the book. Text only: the cells of a table are
  read one after another.
- Windows, Linux and web builds. **(call)** The audio package has no built-in Windows or Linux
  support, and the web has no room for local voices and files. "Computer" means macOS.

## Anti-goals

- A gap between sentences long enough to notice, once a book is playing. (Right after Play or a jump
  a short wait is normal; see "Listening".)
- A Pause that reacts late because a sentence is being prepared.
- Book text, titles or notes in a log, a crash report or an analytics event.
- A layout chosen by device name or orientation instead of window size.

## Constraints

- `docs/rules/` applies: feature folders, bloc, constructor-injected dependencies, drift,
  English and Russian strings, no code generation edits.
- Flutter 3.50.3 or later: 3.50.2 can end the app on Android on the way back from the file picker
  (flutter/flutter 197137). Dart 3.14.2, iOS 15+, Android at Flutter's minimum.
- Flutter reports folds (`MediaQuery.displayFeatures`) on Android only. iPhone Duo support is an
  open pull request (flutter/flutter 193025, open on 2026-12-24).

## Approaches

**Where the voice comes from**

| Way | For | Against |
|---|---|---|
| Phone's own voices | no download, tiny app | different on every phone, often robotic, cannot promise "ten voices" |
| **On-device neural model (picked)** | same good voices everywhere, offline, free | 145 MB download, work for the processor |
| Cloud voices | best quality | not local, not free: ruled out by the request |

**Which model**, run by `sherpa_onnx`:

| Model | Size | Russian | Note |
|---|---|---|---|
| **Supertonic 3 int8 (picked)** | 145 MB | yes, 31 languages | 10 voices in one download, 1 engine setup |
| Kokoro 82M | 132 MB | no | needs a separate GPL phonemizer since sherpa 2.0 |
| Piper | 21 to 67 MB per voice | yes | per-voice licences, needs the same phonemizer |

**How the audio is made**

| Way | For | Against |
|---|---|---|
| Convert the whole book first | simple player | hours of waiting and gigabytes |
| **Sentence by sentence, a little ahead (picked)** | starts in seconds, exact highlighting, instant jumps | needs a buffer that stays ahead of the voice |
| One continuous stream | fewest gaps | highlighting and jumps need word timing the engine does not give |

The owner approved the first and third picks through the screens; the model is **(call)**, shown
to the owner with the screens as "ten free voices, English and Russian".

## The voices

- Engine: `sherpa_onnx` 2.0.4 or later. Versions before 2.0.0 bundled GPL code (espeak-ng); 2.0.0
  removed it. Do not go below 2.0.0.
- Files, from `https://huggingface.co/csukuangfj2/sherpa-onnx-supertonic-3-tts-int8-2026-05-11/resolve/cca5a0e6c96e1d2c720986bf7e75fcc81dee3ae4/<file>`
  (a fixed revision; the server gives any part of a file):

| File | Bytes | SHA-256 |
|---|---|---|
| `duration_predictor.int8.onnx` | 3700147 | `c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db` |
| `text_encoder.int8.onnx` | 36416150 | `c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff` |
| `vector_estimator.int8.onnx` | 78400833 | `20cd86fa5c6effedfda0e7cffe5b0569ca401c440a0c3a1d72bf39286c0db3fd` |
| `vocoder.int8.onnx` | 25991073 | `e923d60f53f95eb1ce235f1dc33ec56d9c057823c96fa6f8acf98f32b0da6152` |
| `voice.bin` | 517168 | `67d5209b0ee8ce6c74105ffbe12fe6a7628aea3b4ba2fcb308a4a67938a93ce8` |
| `unicode_indexer.bin` | 262144 | `8402ca48e5189a8950138580b0fff64db6f072f24ac07cd54ba8b2fbb9883b30` |
| `tts.json` | 8253 | `42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09` |

  Total 145,295,768 bytes, shown as "145 MB". **(call)** Separate files instead of the 129 MB
  archive: no slow unpacking on the phone, and each file is checked on its own.
- A file is fetched in pieces of 2 MB. Finished pieces are kept whatever happens to the app, the
  connection or the disk; only those on their way are fetched again: up to 3 on Android, 6 on iOS.
  iOS gets all that are left when the app leaves the front, or it would hardly go on without it.
  Until the end of that download a pause or a swipe-away on iOS can cost more.
- A file counts as present only after its size and SHA-256 match. A mismatch deletes that file and
  downloads it again once; a second mismatch is an error with "Try again".
- Stored in `<application support>/voices/supertonic-3/`, left out of iCloud and Android backups.
- The download goes on while the app is in the background, can be paused, and carries on after a
  lost connection or a restart of the app.
- Ten voices, engine index 0 to 9. The display names (Nora, Alice, Vera, June, Mila, Oscar, Theo,
  Daniel, Max, Leo) are placeholders of ours; which index is which voice is confirmed by ear in
  the first task.
- Samples: one short sentence per voice in English and in Russian, 20 audio files made with the
  real model and shipped with the app, so voices can be heard before the download.
- Quality steps: 5 (engine default), one place to change it.
- Languages: the engine's 31, plus `na` (it works the language out itself), shown as "Automatic".

**Licence of the model** (OpenRAIL-M): free to use and pass on, but the app must pass on its use
restrictions and the licence text, and generated speech must be disclosed as machine-made. So: the
licence is in the app's licence page, and under the download button stands "Computer-made voices.
By downloading you accept their terms of use", where the last words open the licence. This is a
reading of the licence, not legal advice; have it checked before a store release.

## Reading a book file

One function per format turns a file into the same thing: title, author, language, chapters, and
in each chapter paragraphs of sentences. EPUB, FB2 and DOCX name their title and author. TXT and PDF
give neither: the book is called by its file's name, and the listener may write the author.

- **EPUB**: chapters from the table of contents, falling back to the reading order; text from the
  headings, paragraphs and list items. `META-INF/encryption.xml` that covers more than fonts means
  copy-protected.
- **FB2** (also `.fb2.zip`): chapters from top-level `section`s. Encoding from the XML header.
- **DOCX**: chapters from paragraphs with a Heading 1 style, otherwise one chapter.
- **TXT**: UTF-8 (a few stray bytes allowed), UTF-16 with a mark, otherwise Windows-1251. Blank
  lines separate paragraphs, and the lines between them are joined only when the file looks
  hard-wrapped: most of them are of similar length, about 50 to 90 characters, and they are not one
  line per sentence of dialogue. Otherwise, and without blank lines, every line is a paragraph.
  Decided for the whole file. Chapters at lines that start with "Chapter" or "Глава" and a number;
  otherwise one chapter.
- **PDF**: text per page. Lines joined into paragraphs, words split by a hyphen at a line end
  rejoined, lines that repeat at the top or bottom of most pages (headers, page numbers) dropped.
  Footnotes are read after the paragraph they belong to. Chapters from the outline, otherwise one
  chapter.
- A book without usable chapters longer than 2,000 sentences is cut into "Part 1", "Part 2" at
  paragraph ends. **(call)**
- The format comes from the file's content first and its extension second.
- **Chapter titles** are read aloud: a title taken from the file is the first sentence of its
  chapter, shown as the heading, marked and tappable like any other, and not repeated when the text
  itself starts with it. Titles we make up ("Part 1", a file name) are shown but not spoken. **(call)**
- **Sentences** end at `.`, `!`, `?`, `…` and their CJK forms, with closing quotes and brackets
  kept. Not after common English and Russian abbreviations ("Mr.", "т. е."), single initials, or
  inside numbers. A sentence longer than 300 characters is cut at the last comma, semicolon,
  colon or dash before the limit, otherwise at a space. **(call)**, 300 is the engine's own limit.
- **Language**: from the file when the engine speaks it; otherwise Ukrainian for Cyrillic text with
  `і ї є ґ`, Russian for other Cyrillic, "Automatic" for the rest. Always changeable. **(call)**
- **Book is ready**: title, author, language and voice can be changed. Tapping Chapters shows the list
  of what was found, to look at only. **(call)** The same screen opens later as "Book details" from
  the book's menu in the Library, so a wrong language never means adding the book again.
- Reading runs off the main thread; the screen shows progress and a Cancel.
- The extracted text is saved; the original file is not copied. **(call)** Smaller and simpler; the
  cost is that a better reader later means adding the book again.
- The same file added twice (same SHA-256) opens the existing book.

What can go wrong, each with its own screen in the style of screen 11 and "Choose another file":

| Case | Heading |
|---|---|
| PDF with under 20 letters per page on average | This PDF is photos of pages |
| Copy-protected, or a PDF that needs a password | This book is locked |
| Kindle or another unknown format | This kind of file can't be read yet |
| Damaged file | This file is damaged |
| No text at all | There is no text in this book |

## Listening

- **Speaking.** Sentences are turned into audio one at a time, off the main thread, and kept ahead
  of the voice: at least 3 sentences and 30 seconds. Finished audio more than 5 sentences behind is
  deleted. Preparing never holds up a button.
- **The first sound** after Play or a jump comes within 2 seconds as a rule. When nothing is ready and
  the sentence is longer than 80 characters, its beginning is made first (up to the first comma,
  semicolon, colon or dash between 30 and 80 characters, otherwise the last space before 80) and the
  rest while it plays; the whole sentence stays marked. A wait over 0.3 seconds shows a ring around
  the Pause button. **(call)**
- **Following.** The current sentence has the yellow marker and is scrolled into the upper third.
  If the listener scrolls away, following stops and a "Back to the voice" button appears.
- **Buttons.** Next and previous sentence. Next paragraph goes to its first sentence. Previous
  paragraph goes to the start of the current one, or, when already there, to the paragraph before.
  At the ends of the book nothing happens. Chapters are crossed. Tapping a sentence jumps to it.
  Jumping keeps playing if it was playing and stays paused if it was paused.
- **Speed.** 1, 1.25, 1.5, 2, 0.75, cycling. Applied while playing, pitch kept. One setting for all
  books. **(call)**
- **Voice.** A default, and one per book. Changing it during a book restarts the current sentence
  in the new voice.
- **Time.** "4 min" and "51 min left" are for the chapter, at the current speed, estimated from
  letters and corrected with the lengths actually heard.
- **Place.** Saved at every new sentence. Opening a book shows it paused at that sentence. "Save
  place" adds or removes a mark on the current sentence; marks are listed under Saved places, or
  under the notes where a pane or a column shows those.
- **End.** The last sentence finishes, the book is "Finished", and Play starts it from the top.
- **Outside the app.** Keeps playing with the screen off. Lock screen and headphones: play, pause,
  next and previous sentence. A call pauses and resumes after; unplugged headphones pause.
- **Sleep timer.** 15 minutes, 30 minutes, 1 hour, This chapter, and Off when one is set. **(call,
  Off)** Minutes count only while playing. When time is up the current sentence finishes, then it
  pauses.
- **Problem with one sentence.** If a sentence cannot be spoken it is skipped. Three in a row pause
  with a message. **(call)**

## Notes

- A note belongs to a sentence: it keeps the sentence's words and the listener's text (not empty,
  up to 5,000 characters). Opening "New note" pauses; saving or closing resumes if it was playing.
- The Notes tab lists all notes by book, in book order. "Play from here" opens the book there and
  plays. A note can be edited and deleted (with a question first).
- Sentences with a note have the blue marker; yellow wins when both apply.
- Deleting a book deletes its notes and marks, and the question says so.

## Library and moving around

- Three tabs: Library, Notes, Voices. The player opens above the tabs; on Notes and Voices a small
  bar shows the book being read.
- Library: the last opened book as the Continue card, then the others by last opened. "Chapter 21
  of 34", "Not started" or "Finished". A long press or right click offers "Delete book".
- First launch: Choose a voice, then Downloading, then the Library. Later launches start in the
  Library. If the voices are missing (removed, or still downloading), the player shows the text and,
  in place of the buttons, the download.
- Voices tab: the ten voices with samples, the default marked, "Voices use 145 MB" and Remove (with
  a question; books and notes stay).

## Look

Fonts Onest (interface) and Literata (reading), shipped with the app, both with Cyrillic, both
under the Open Font License. Yellow belongs to the voice: the sentence it is on, its progress, the
button that starts it, the sample that is playing, the chosen timer. Blue belongs to notes. Nothing
else uses either.

| Token | Day | Night |
|---|---|---|
| background | `#F3F5F6` | `#0F1214` |
| surface | `#FFFFFF` | `#1A1F23` |
| ink | `#15191C` | `#E4E8EA` |
| muted | `#55606A` | `#9DA8AF` |
| line | `#DCE1E4` | `#2C3338` |
| voice | `#FFE14D` | `#F2D74A` |
| voice behind a sentence / its ink | `#FFE14D` / `#15191C` | `#574900` / `#FFF0A3` |
| note / its ink | `#D3E5FF` / `#1D4A86` | `#1C3558` / `#A9CBFF` |

Theme follows the system, or Day or Night from "Aa", which also sets the reading size (5 steps:
17, 19, 21, 24, 28). Covers are drawn: a solid colour, the title, and six lines, one of them yellow
at the reading position. Interface text scale is honoured up to 1.5.

### Layout by window size

Checked in this order, in logical pixels, by one pure function. A fold counts only when it is half open
or physically separates the screen; a flat, seamless one is ignored:

| Condition | Listening screen | Example |
|---|---|---|
| half-open fold that runs across | text above the fold, large controls below | Android flip phone |
| such a fold that runs down | text and the pane, one on each side, at any size | book-style foldable, half open |
| width ≥ 1100 and height ≥ 700 | chapters, text with controls, notes | tablet sideways, computer |
| width ≥ 800, width > height, height ≥ 480 | text, and a pane that switches Notes / Chapters | Duo open, foldable open |
| otherwise | text only; chapters and notes open as sheets | phones, tablet upright |

Separately: controls stand in a strip at the right edge when height < 700 and width ≥ 440 (Duo
closed and open, phone sideways), otherwise at the bottom. On the Duo the strip shares that edge with
the camera, the clock and the Wi-Fi sign, and the buttons start below them, 164 from the top. In the
half of a small folded window that is too narrow for the strip and the pane side by side, the buttons stand under the pane. No text or button
crosses a fold that counts. Tabs: right edge when controls would be there; a left rail
when width ≥ 600; otherwise a bottom bar. With a fold that runs across and counts,
the tabs are a bottom bar at every size, since a rail or a side strip would cross it.
A bottom bar divides at a fold that runs down: as many tabs on each side as its share of the width has
room for, two and one with the fold in the middle. A rail or a strip that such a fold would cross
gives way to that bar.

The other pages by a fold that counts:

- **Fold across.** Library, Voices, the first launch and the pages with buttons at the end (adding a
  book, the download) stand above the fold and scroll there; their buttons and the tabs stand below
  it. Where the part above is less than 240 high and the part below is higher, all of the page
  stands below. Pages without such buttons, sheets and dialogs take one part by the same rule.
- **Fold down.** Library: one book as a card on the left, "Other books" on the right. Voices and
  the first launch: the title, the sample and the buttons on the left, the voices on the right. All
  other pages, sheets, dialogs and messages stand on one side.
- A half has room for a page from a width of 150, and 120 more times the text scale. The Library's
  right half needs less for its covers: 100, and the same for the text. Where one of the two has less,
  all of the page stands on one side: the left, unless only the right has room, or neither has and the
  right is wider.
- Before any book was opened, the card on the left is the newest book, with "Start listening" and
  without a quote. Without a fold there is no such card.

The iPhone Duo half-folded gets the plain tall layout, which already puts controls on the lower
half, and picks up the fold layout by itself once Flutter reports the fold. **(call)**

Everything works with a screen reader, 48 px touch targets, and on macOS a keyboard: Space plays
and pauses, arrows left and right move by sentence, with Shift by paragraph.

## Privacy

This version adds one network request, the voice download. Crash reports stay as the project has them:
nothing is sent until the owner connects Firebase (phones, macOS) or sets a Sentry key. Even then they
never contain book text, titles, file names or notes. No analytics
events are added in this version. **(call)**

## Changes from the approved screens

- 129 MB became 145 MB (see "The voices").
- A line about computer-made voices and their terms under the download button.
- Chapters on "Book is ready" can be looked at, not changed.
- New small states the screens do not show: the ring while a sentence is prepared, "Book details",
  reading progress with Cancel, the other four problem
  screens, "Off" in the timer, "Back to the voice", book deletion.
- Contents, with Chapters and Saved places, is a sheet over the player, not a page of its own.
- Where a pane or a column shows the notes, all saved places of the book stand under them, each with
  its chapter, below the title "Saved places in this book".
- A sentence has one note as the listener meets it: "Note" on a sentence that has one opens it.
- Editing and deleting a note: a tap on a note opens it in the sheet of "New note", with "Delete";
  beside the list "Edit" stands between "Play from here" and "Delete", and the chosen note has a
  border of ink. With a fold that runs across, the note stands below it.
- The sheet shows the whole sentence, which scrolls away from the field while it is written in; the
  lists cut a long one. Over the passage of a note stands "Chapter 1, A Scandal in Bohemia", or the
  title alone when it begins with a number of its own ("Chapter IV", «Глава 7», "7. The Pier").
- Closing the sheet with text that is not saved asks first. Over the keyboard in a low window Save
  stands beside the title, and the rest scrolls.

## Proof that it works

The riskiest assumption is that a phone makes speech faster than it is heard. The first task
measures it on a real phone before anything else is built, in a release build:

- Time to make a sentence ÷ its length is **0.4 or less** on average (at 2× speed that still leaves
  a margin) with the screen off for 10 minutes, on one iPhone and one mid-range Android phone from
  2023 or later. That Android phone then stands for the slowest phone we promise.
- First sound within 2 seconds of Play with the voice loaded, using the short beginning.
- English and Russian sound right to the owner, who also names the ten voices.

If it fails: try 3 quality steps, then 2 threads against 4, then come back to the owner with
numbers and Piper as the alternative. The owner decided on 24 December 2026, with no phone at hand,
that the whole app is built before the phone test, after the voice had passed on the Mac, simulators and
emulators (`docs/voice-test.md`). The phone test comes when a phone is at hand, and before any release; what it
shows may still change the engine settings or the engine. If only one kind of phone is at hand, the other is
measured before a release too. If one passes and the other fails, the owner decides.

## Left to the builder

File and class structure within the project rules, widget breakdown, animation, wording of small
labels in the tone of the screens, exact abbreviation lists, and the shape of tests.
