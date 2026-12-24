import 'package:drift/drift.dart';

/// The books of the library. Everything else here belongs to one of them and goes with it.
class Books extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()();

  TextColumn get author => text().nullable()();

  /// A language the voices speak, or `na` for the voice to work it out itself.
  TextColumn get language => text()();

  /// The kind of the file it came from: the name of a `BookFormat` of book_reader.
  TextColumn get format => text()();

  /// The SHA-256 of that file, in hexadecimal: the same file is one book.
  TextColumn get sourceHash => text().unique()();

  /// The voice chosen for this book; `null` for the default one.
  IntColumn get voice => integer().nullable()();

  /// Which cover colour it has; any number, the colours go round.
  IntColumn get colorIndex => integer()();

  IntColumn get sentenceCount => integer()();

  /// The position of the sentence to be read next.
  IntColumn get currentSentence => integer().withDefault(const Constant(0))();

  BoolColumn get finished => boolean().withDefault(const Constant(false))();

  DateTimeColumn get addedAt => dateTime()();

  /// `null` until the book is opened.
  DateTimeColumn get openedAt => dateTime().nullable()();
}
