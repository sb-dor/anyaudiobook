# book_reader

Turns a book into what the app reads aloud: chapters, paragraphs and sentences, and the book's
language. Exported by `lib/book_reader.dart`:

- `BookText` and `ChapterText`, what a book file becomes.
- `bookFormat`, which tells the kind of a file by its content and then its extension, and
  `readBook`, which reads an EPUB, FB2 (also zipped), DOCX or TXT file.
- `BookProblemException` with its `BookProblem`, the only way a bad file leaves those two.
- `splitSentences`, which cuts a paragraph into sentences the engine can speak, and
  `shortBeginning`, which cuts off the start of a long one so that it can be heard sooner.
- `detectLanguage` and `speechLanguages`, the 31 languages the voices speak.

Pure Dart, without Flutter. Code is in `lib/src/`, the tests in `test/`.

Book text never goes into a log or an error message.

## Untrusted files

A book file may be broken or hostile. `readBook` is synchronous and takes as long as the book is
large: call it in `Isolate.run`. Zips are read in memory and nothing is written to disk; what one
entry and one book may unpack to is limited (`lib/src/zip_book.dart`), and so are the depth and
size of XML and HTML (`lib/src/markup.dart`).

## Choices the formats leave open

- EPUB chapters are the top level of the table of contents. A level with a single line is a
  wrapper, and a part with more than 80,000 characters is read by the chapters listed under it.
  Pages marked `linear="no"` are left out. Without a table, each page is a chapter.
- FB2 chapters are the top sections; when there is only one, the sections in it.
- DOCX chapters start at the paragraphs of the first heading level.

## Commands

All packages of this repository are members of one pub workspace (`resolution: workspace`), so
there is a single `pubspec.lock`, at the repository root.

Install dependencies, from any folder:

```bash
flutter pub get
```

Add a dependency to this package only (add `--dev` for a dev dependency):

```bash
cd packages/book_reader && flutter pub add <dependency>
```

Run the tests of this package:

```bash
cd packages/book_reader && flutter test
```
