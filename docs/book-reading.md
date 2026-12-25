# Book reading

How a file becomes a book that can be read aloud: what each format gives, how large a file may be, and what
the listener sees when it fails. How each reader finds chapters, paragraphs and footnotes is in
[the package's README](../packages/book_reader/README.md), under "Choices the formats leave open".

## The way of a file

1. `lib/book_adding/data/book_file_picker.dart` lets the listener choose a file. Android has a picker of its
   own (`BookPickerPlugin.kt`), because `file_selector` reads the whole file into memory there. On Android
   and iOS the app gets a copy, which it deletes afterwards.
2. `lib/book_adding/data/book_adding_repository.dart` works in other isolates, so the page stays smooth and
   Cancel can end it. It works out the SHA-256 checksum of the file first: a file that is in the library
   already is not read again.
3. `bookFormat` tells the kind of the file, `readBook` reads it. A PDF goes through
   `lib/book_adding/data/pdf_text_source.dart` and `pdfBook` instead.
4. The listener may change the title, author, language and voice. Then the book is saved in one
   transaction: all of it, or nothing.

The app keeps the text, not the file.

The readers are in `packages/book_reader`, in pure Dart. Only PDF needs a plugin (`pdfrx`, which holds
PDFium), so the app takes the lines out of a PDF and the package makes a book of them.

## Which kind of file it is

The content decides, the extension only where the content cannot
(`packages/book_reader/lib/src/book_format.dart`). A file named `.pdf` that holds an EPUB is read as an EPUB.
A file named `.epub`, `.fb2`, `.docx` or `.pdf` whose content is not recognised counts as damaged.

Of an unknown kind are old Word files (`.doc`), RTF and Kindle books under any name, and a file with any other
extension whose content is not recognised, such as a `.zip` without a book in it or a `.txt` that is no text.

## What each format gives

| | Chapters | Title and author | Not read aloud |
|---|---|---|---|
| EPUB 2 and 3 | The table of contents; without one, every page | From the file | Pictures, footnotes marked as such, pages marked as beside the text, what the book hides (`hidden`) |
| FB2, also zipped | The top sections | From the file | Pictures, bodies with notes and comments |
| DOCX | Headings of the first level | From the file | Pictures, headers, footers, footnotes, numbers of automatic lists, deleted text |
| TXT | Lines like "Chapter 1" or "Глава 1" | No author | Nothing of its own |
| PDF | The outline | No author | Pictures, running heads, page numbers |

Where a file gives no title, the book is called by the file's name.

What a listener may notice:

- The cells of a table are read one after another in EPUB, FB2 and DOCX. In PDF tables are not known, and
  their words may come in a wrong order.
- Footnotes are read in PDF, after the paragraph they belong to. EPUB, FB2 and DOCX leave out the footnotes
  the file marks as such. Notes that are not marked, and all of a TXT, are read as text; those that an EPUB
  hides until they are tapped are not.
- A TXT with "Chapter One" in words has no chapters.

## From text to sentences

All formats share these rules, in `packages/book_reader/lib/src/raw_book.dart`:

- A chapter's title is read aloud as its first sentence. A heading of more than 200 characters is no title,
  but text.
- A chapter without a title gets a name that is shown and not read. The first chapter of the book takes the
  book's title. Any other is "Part N" or "Часть N", where N is its number among the chapters without a
  title.
- A book with text in one chapter only is cut into parts of up to 2,000 sentences, at the end of a
  paragraph.
- The language is the one the file names, if the voices speak it. Otherwise Russian and Ukrainian are known
  by their letters, and anything else is "Automatic" (`packages/book_reader/lib/src/language.dart`).

`splitSentences` (`packages/book_reader/lib/src/sentences.dart`) cuts a paragraph into sentences. It knows
common English and Russian abbreviations and initials. In doubt it does not cut: a long sentence sounds
better than half of one. A sentence has at most 300 characters, the limit of the engine; a longer one is cut
at a comma or another mark, else at a space.

A saved place, a note and the narrator all count sentences. A change of these rules therefore changes only
books that are added later: those in the library keep the sentences they have.

## Limits of size

A book may be broken or made to do harm. What it may unpack to is limited:

| What | At most | Where |
|---|---|---|
| One file inside a zip | 64 MiB | `packages/book_reader/lib/src/zip_book.dart` |
| All that is read of one zip | 128 MiB | the same |
| Depth of the elements | 256 | `packages/book_reader/lib/src/markup.dart` |
| Elements and runs of text in one page | 3,000,000 | the same |

A zip over its limits counts as damaged. Pictures in an EPUB or a DOCX do not count, for they are never
unpacked. Those in a zipped FB2 do: they are part of its one file.

An EPUB page or an FB2 past the last two limits is still read, but less exactly, as one that is not
well-formed: see "Untrusted files" in the package's README. A DOCX past them counts as damaged.

The size of the file itself has no limit, nor has that of an FB2 that is not zipped. The whole file is in
memory while its SHA-256 checksum is worked out. What a very large file does on a phone with little memory
has not been measured.

## What the listener sees

`BookProblem` (`packages/book_reader/lib/src/book_problem.dart`) names what can be wrong with a file.
`lib/book_adding/widgets/book_problem_screen.dart` says it in words, with a button to choose another file:

| Problem | Words | When |
|---|---|---|
| `photosOfPages` | This PDF is photos of pages | Fewer than 20 letters a page on average. The app does not recognise text in pictures |
| `locked` | This book is locked | A password, or an EPUB protected by its shop |
| `unknownKind` | This kind of file can’t be read yet | None of the five formats |
| `damaged` | This file is damaged | It cannot be read as what it is, or is a zip over the limits above |
| `noText` | There is no text in this book | Nothing left to read |

Two more are not the file's fault: "Not enough space", with "Try again", and "Something went wrong".

Errors never carry words of the book or the name of the file. For an unexpected one only its type is reported
(`BookReadingException`).

## Tests

`packages/book_reader/test/` builds its books in the tests, so no foreign book lies in the repository.
`integration_test/pdf_text_test.dart` reads PDF files with the real PDFium on a device.
