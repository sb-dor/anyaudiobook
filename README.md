# Anyaudiobook

**Turn any book you own into an audiobook, on your own device.** Add a PDF, EPUB, FB2, DOCX or TXT file, choose
a voice, and listen. The voices are free and work on the device: once they are downloaded no internet is needed,
and the app sends your books nowhere (the system's own backup may hold your library).

A Flutter app for Android, iOS and macOS, in English and Russian.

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

## What it does

- **Ten voices, heard before the download.** Each has a sample in English and in Russian. One download of about
  145 MB brings all ten, and they read 31 languages.
- **Move as you read:** back and forward by a sentence or a paragraph, or tap a sentence to go on from there. The
  text follows the voice.
- **Your place is kept**, to the sentence. You can save other places too.
- **Notes** on the sentence you hear, all in one list, each with the way back to its place.
- **Listening like any audiobook:** with the screen off, from the lock screen and headphones, at five speeds, with
  a sleep timer.
- **Every kind of screen:** phones, foldables, the iPhone Duo, tablets and the Mac, by day and by night.

The first version is ready but not in the stores yet; [the changelog](CHANGELOG.md) has everything it does.

## Start

You need Flutter 3.50.4. `pubspec.yaml` refuses anything older than 3.50.3, because 3.50.2 can end the app on
Android phones with OpenGL ES on the way back from the file picker
([flutter#197137](https://github.com/flutter/flutter/issues/197137)).

```bash
make generate   # the packages and the generated code
make run        # the app, on a connected device or simulator
```

The generated code (`*.freezed.dart`, `*.g.dart` and the translations) is not in git, so the app does not build
before the first `make generate`. Run it again after you pull changes or switch branches.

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
