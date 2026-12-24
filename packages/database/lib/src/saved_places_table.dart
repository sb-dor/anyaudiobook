import 'package:database/src/books_table.dart';
import 'package:drift/drift.dart';

/// The sentences the listener marked to come back to.
class SavedPlaces extends Table {
  IntColumn get bookId => integer().references(Books, #id, onDelete: KeyAction.cascade)();

  /// The position of the sentence.
  IntColumn get sentence => integer()();

  /// The words of the sentence.
  TextColumn get quote => text()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, sentence};
}
