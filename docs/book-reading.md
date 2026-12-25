# Book reading

How a file becomes a book that can be read aloud: what each format gives, what is left out, and what the
listener sees when it fails. The finer choices, above all those for PDF, are in
[the package's README](../packages/book_reader/README.md).

## The way of a file

1. `lib/book_adding/data/book_file_picker.dart` lets the listener choose a file. Android has a picker of its
   own (`BookPickerPlugin.kt`), because `file_selector` reads the whole file into memory there. On Android
   and iOS the app gets a copy, which it deletes afterwards.
2. `lib/book_adding/data/book_adding_repository.dart` works in other isolates, so the page stays smooth and
   Cancel can end it. It takes the SHA-256 of the file first: a file that is in the library already is not
   read again.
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
A file with a known extension and unknown content counts as damaged, not as unknown.

Not read: old Word files (`.doc`), RTF, Kindle books, and anything else that is not in the table below.

## What each format gives

| | Chapters | Title and author | Left out |
|---|---|---|---|
| EPUB 2 and 3 | The table of contents; without one, every page | From the file | Pictures, footnotes marked as such, pages marked as beside the text |
| FB2, also zipped | The top sections | From the file | Pictures, bodies with notes and comments |
| DOCX | Headings of the first level | From the file | Pictures, headers, footers, footnotes, numbers of automatic lists |
| TXT | Lines like "Chapter 1" or "Глава 1" | The file's name, no author | Nothing of its own |
| PDF | The outline | The file's name, no author | Pictures, running heads, page numbers |

- **EPUB** (`packages/book_reader/lib/src/epub_book.dart`). A chapter of the contents with more than 80,000
  characters is read by the entries under it. Pages marked `linear="no"` are read only if the contents name
  them.
- **FB2** (`packages/book_reader/lib/src/fb2_book.dart`). One section around all others is taken for a
  wrapper. Old Russian encodings such as Windows-1251 and KOI8-R are read.
- **DOCX** (`packages/book_reader/lib/src/docx_book.dart`). A heading is known by its style, also in a
  translated Word or in a style based on it. Text that was deleted with changes tracked is not read.
- **TXT** (`packages/book_reader/lib/src/txt_book.dart`). UTF-8, UTF-16 or Windows-1251. Every line is a
  paragraph, unless the whole file looks wrapped at 50 to 90 characters and has blank lines between its
  paragraphs. A number written as a word ("Chapter One") starts no chapter.
- **PDF** (`packages/book_reader/lib/src/pdf_book.dart`). A PDF knows only where letters stand, so
  paragraphs, columns, drop capitals and words cut by a hyphen are worked out from the places and the sizes.
  The rules are made for books: no more than two columns are told apart, and tables are not known. Footnotes
  **are** read, after the paragraph they stand under, unlike in EPUB and FB2.

Text in tables is read cell by cell in EPUB, FB2 and DOCX.

EPUB and FB2 files are often not well formed. Such a page is read as HTML, and if that would take too long,
only its text is taken (`packages/book_reader/lib/src/html_page.dart`).

## From text to sentences

All formats share these rules, in `packages/book_reader/lib/src/raw_book.dart`:

- A chapter without text is dropped. A chapter's title is read aloud as its first sentence, and not a second
  time when the text begins with it.
- A chapter without a title gets a name that is shown and not read: the book's title for the first, then
  "Part 1" or "Часть 1".
- A book with text in one chapter only is cut into parts of up to 2,000 sentences, at the end
  of a paragraph.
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
| Depth of XML and HTML | 256 | `packages/book_reader/lib/src/markup.dart` |
| Nodes of one page | 3,000,000 | the same |

A zip over its limits counts as damaged. Pictures in an EPUB or a DOCX do not count, for they are never
unpacked. Those in an FB2 do: they are part of its one file.

The size of the file itself has no limit, and the whole file is in memory while its sum is worked out. What
a very large file does on a phone with little memory has not been measured.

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
