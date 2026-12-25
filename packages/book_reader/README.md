# book_reader

Turns a book into what the app reads aloud: chapters, paragraphs and sentences, and the book's
language. Exported by `lib/book_reader.dart`:

- `BookText` and `ChapterText`, what a book file becomes.
- `bookFormat`, which tells the kind of a file by its content and then its extension, and
  `readBook`, which reads an EPUB, FB2 (also zipped), DOCX or TXT file.
- `BookProblemException` with its `BookProblem`, the only way a bad file leaves those two and
  `pdfBook`.
- `pdfBook`, which rebuilds a PDF from the lines of its pages (`PdfPageLines`) and its outline
  (`PdfOutlineEntry`). The app gets these with `pdfrx` (`lib/book_adding/data/pdf_text_source.dart`
  in the app); this package does not read PDF files.
- `splitSentences`, which cuts a paragraph into sentences the engine can speak, and
  `shortBeginning`, which cuts off the start of a long one so that it can be heard sooner.
- `detectLanguage` and `speechLanguages`, the 31 languages the voices speak.

Pure Dart, without Flutter. Code is in `lib/src/`, the tests in `test/`.

Book text never goes into a log or an error message.

## Untrusted files

A book file may be broken or hostile. `readBook` is synchronous and takes as long as the book is
large: call it in `Isolate.run`. Zips are read in memory and nothing is written to disk; what one
entry and one book may unpack to is limited (`lib/src/zip_book.dart`), and so are the depth and
size of XML (`lib/src/markup.dart`).

A page that is not well-formed XML, or is past those limits, is read as HTML, within limits
of its own (`lib/src/html_page.dart`); past them only its text is taken, without structure. FB2 is
read the same way, and keeps its sections, titles and data when only the text can be taken. A tag or
a comment that would hide the rest of a page (`<script>`, `<title>`, `<!--` and the like, never
closed) is left out.

## Choices the formats leave open

The rules all formats share, and what the listener gets, are in `docs/book-reading.md` at the root of the
repository.

- EPUB chapters are the top level of the table of contents. A level with a single line is a
  wrapper, and a part with more than 80,000 characters is read by the chapters listed under it.
  Pages marked `linear="no"` are left out unless the table points at them or all are marked so.
  Without a table, or with one that cannot be read, each page is a chapter. Elements with the attribute
  `hidden`, whatever its value, are not read.
- FB2 chapters are the top sections; when there is only one that holds several, the sections in
  it. Text before the first section is a chapter; text after a section belongs to it. A body
  title that only says the book's name and author is not read; another one opens the first chapter
  that has text.
- DOCX chapters start at the paragraphs of the first heading level, known by the name of the style in
  several languages, by a style based on it, or by the outline level of the style or the paragraph.
  Text deleted or moved away with changes tracked is not read.
- TXT chapters start at lines like "Chapter 1" or "Глава 1". Lines are joined into paragraphs only
  when the whole file looks hard-wrapped (most of them 50 to 90 characters long) and blank lines part
  it. A heading with no text under it, as in a list of contents, is left out.
- TXT is read as UTF-8 or UTF-16 by its byte order mark, else as UTF-8, else as Windows-1251. FB2 and
  the other XML files may also declare an encoding, such as KOI8-R (`lib/src/text_decoding.dart`).
- PDF lines are joined into paragraphs. A paragraph breaks at a gap over one and a half line
  pitches, at an indent, around larger type and rows of stars, and at a page or column end after a
  short line that ends a sentence. An indented quotation, its lines open-ended or three and more in
  a row none of which ends short, stays one paragraph. Three lines or more that keep in from both
  sides have margins of their own. A drop or raised capital is read with its word; a drop capital
  is one with a second line beside it, above its foot, whatever its height.
- What is larger or smaller is told by the size of type, which the app estimates from the ink of
  the letters, or of the digits where there are none (`PdfLine.size`); the box of a line tells only
  where it stands. The estimate is right for Times and up to a fifth too large for wide sans faces:
  compare sizes with sizes, not with heights.
- A hyphen at a line end stays before a capital or a digit, else as the book writes the word
  elsewhere, else after the Russian particles and prefixes that take one; else it goes. "во-первых"
  and "всё-таки" always keep it.
- At the top and bottom of a PDF page, two rows deep, what half the pages (or half those of one
  side) or three pages in a row say is dropped, and so is the number of the page, known from how
  other pages count. A row in larger type, or further into the page, is a heading and stays.
- Footnotes (smaller type at the bottom, after a gap) are read after the paragraph that runs over
  their page. The lines under a gap are judged together, by their middle size. Small type without
  a note mark that goes on overleaf is text, not a footnote.
- Columns are those with lines side by side, read left first; no more than two are told apart.
  Chapters are the top level of the outline, as in EPUB; on one page they are cut at the lines that
  say their titles.
- Not told apart in PDF: chapter numerals at the size of the text on chapters of one page,
  paragraphs parted only by a small gap, and a title as the running head of very short chapters.
  Inset verse whose lines go on in small letters is one paragraph, a quotation of two inset lines
  has a break, and a greeting without an indent joins the first paragraph of its letter.
- The PDF rules are in `lib/src/pdf_*.dart`, a file for each step, `pdf_book.dart` in front.
- A chapter's title is said once: headings under it that make it, or use it up piece by piece
  from its start or end, are not read again (the cases are tabled in `test/raw_book_test.dart`).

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
