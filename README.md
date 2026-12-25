# Anyaudiobook

An app that reads your own books aloud: PDF, EPUB, FB2, DOCX and TXT. The voices work on the device, so the app
sends your books nowhere (the system's own backup may hold your library), and once the voices are downloaded no
internet is needed. It runs on Android, iOS and macOS.

<p>
  <img src="docs/images/library.png" width="195" alt="The library: the book to go on with, and the other books below it">
  <img src="docs/images/voices.png" width="195" alt="The choice of a voice: each one can be heard before the download">
  <img src="docs/images/player.png" width="195" alt="The player: the sentence being read is yellow, a sentence with a note is blue">
  <img src="docs/images/notes-dark.png" width="195" alt="The notes of all books, in the dark theme">
</p>

On a device that folds, the pages change with the fold:

<p>
  <img src="docs/images/duo-folded.png" height="250" alt="The library on a folded iPhone Duo">
  <img src="docs/images/duo-open.png" height="250" alt="The library on an open iPhone Duo: the book to go on with at the left, the other books at the right">
  <img src="docs/images/foldable-half-open.png" height="250" alt="The player on a half-open Android foldable: the text at the left, the notes and buttons at the right">
</p>

## Start

You need Flutter 3.50.4. `pubspec.yaml` refuses anything older than 3.50.3, because 3.50.2 can end the app on
Android phones with OpenGL ES on the way back from the file picker
([flutter#197137](https://github.com/flutter/flutter/issues/197137)).

```bash
make get    # the packages
make run    # the app, on a connected device or simulator
```

The app downloads the voices itself, about 145 MB, when you ask it to. It runs without any keys; without a
Sentry address it sends no crash reports.

## Work

```bash
make generate   # after a change of annotated classes or database tables
make l10n       # after a change of the texts in lib/_core/localization
make precommit  # generate, format, analyze and test
make help       # everything else
```

## Where things are

- `lib/`: the app, a folder for each feature.
- `packages/`: what does not need the app, such as the readers of book files (`book_reader`), the `database`
  and the colours and shared widgets (`ui`).
- `integration_test/`: tests that need a device.
- `docs/`: how it works.
  - [Listening](docs/listening.md): from a sentence to sound.
  - [Book reading](docs/book-reading.md): from a file to sentences.
  - [The voice test](docs/voice-test.md): what was measured, and the traps found.
  - [The design](docs/superpowers/specs/2026-12-24-audiobook-v1-design.md): what the first version should do.
  - [How the project is run](docs/project-process.md): the boards in Notion and the path of a task (in Russian).
- [AGENTS.md](AGENTS.md): the rules for the code, one file for each topic.
- [CHANGELOG.md](CHANGELOG.md): what changed for the people who use the app.
