# database

The drift database of the apps of this repository: `AppDatabase`, exported by
`lib/database.dart`. Its tables are in `lib/src/`, next to `lib/src/database.dart`. Apps import
`package:database/database.dart`. The error log is not here: it has its own file, in `telemetry`.

## What it holds

| Table | A row is | Key |
|---|---|---|
| `books` | a book of the library | `id`; `source_hash` (SHA-256 of the file) is unique |
| `chapters` | a chapter | `book_id`, `position` |
| `sentences` | a sentence of the text | `book_id`, `position` (from 0 through the whole book) |
| `notes` | what the listener wrote about a sentence | `id` |
| `saved_places` | a marked sentence | `book_id`, `sentence` |

Foreign keys are on: deleting a book deletes its chapters, sentences, notes and saved places.

`AppDatabase.defaults` runs SQLite on a background isolate, in the folder whose path the app gives:
the app support directory, which the user and other apps do not see (the system's backups may
include it).

The app finds that folder, and the temporary one, before it builds the database, and fails its
start without the path if it cannot. drift opens a connection at once, so an error of looking for a
folder from inside it would be thrown with no one to catch it.

## No values in errors or logs

The text of books and notes is bound to statements, and the error of SQLite repeats those values.
`AppDatabase` replaces every error of opening the database and of a statement with a
`DatabaseException`, which keeps only SQLite's code and message, and for any other error its type
(the error of a folder that cannot be made holds its path). Keep statement logging off (`logStatements`, `isolateDebugLog`), and do
not write values into SQL text.

## Commands

All packages of this repository are members of one pub workspace (`resolution: workspace`), so
there is a single `pubspec.lock`, at the repository root. Run the commands below from the
repository root unless a line starts with `cd`.

Install dependencies. This resolves the whole workspace, whichever folder you run it in:

```bash
flutter pub get
```

Add a dependency to this package only (add `--dev` for a dev dependency):

```bash
cd packages/database && flutter pub add <dependency>
```

Generate code for this package only:

```bash
cd packages/database && dart run build_runner build -d
```

Generate code for every package of the workspace, from the repository root:

```bash
dart run build_runner build --workspace -d
# or
make generate
```

Run this package's tests:

```bash
cd packages/database && flutter test
```

## Changing the schema

Tables and migrations live only in this package. Change them if you know database design and
migrations; leave them to whoever does otherwise.

For every schema change:

1. Add or edit the table in `lib/src/` and list it in `tables:` of `@DriftDatabase` in
   `lib/src/database.dart`.
2. Raise `schemaVersion` in `AppDatabase`.
3. The `migration` of `AppDatabase` only turns foreign keys on: the first time the schema changes,
   give its `MigrationStrategy` an `onUpgrade`. After that, add one step per version.
4. Run this package's generator:

```bash
cd packages/database && dart run build_runner build -d
```
