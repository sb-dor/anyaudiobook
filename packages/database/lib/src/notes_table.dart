import 'package:database/src/books_table.dart';
import 'package:drift/drift.dart';

/// What the listener wrote about a sentence.
@TableIndex(name: 'notes_book', columns: {#bookId, #sentence})
class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get bookId => integer().references(Books, #id, onDelete: KeyAction.cascade)();

  /// The position of the sentence.
  IntColumn get sentence => integer()();

  /// The words of the sentence.
  TextColumn get quote => text()();

  /// The listener's text.
  TextColumn get content => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}
