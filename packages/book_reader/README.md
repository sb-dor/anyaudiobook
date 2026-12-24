# book_reader

Turns a book into what the app reads aloud: chapters, paragraphs and sentences, and the book's
language. Exported by `lib/book_reader.dart`:

- `BookText` and `ChapterText`, what a book file becomes.
- `splitSentences`, which cuts a paragraph into sentences the engine can speak, and
  `shortBeginning`, which cuts off the start of a long one so that it can be heard sooner.
- `detectLanguage` and `speechLanguages`, the 31 languages the voices speak.

Pure Dart, without Flutter. Code is in `lib/src/`, the tests in `test/`.

Book text never goes into a log or an error message.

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
