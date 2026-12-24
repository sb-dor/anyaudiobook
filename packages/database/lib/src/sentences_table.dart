import 'package:database/src/books_table.dart';
import 'package:drift/drift.dart';

/// The text of a book, a row for each sentence.
class Sentences extends Table {
  IntColumn get bookId => integer().references(Books, #id, onDelete: KeyAction.cascade)();

  /// Counted from 0 through the whole book, across its chapters.
  IntColumn get position => integer()();

  /// The position of its chapter.
  IntColumn get chapter => integer()();

  /// Its paragraph, counted from 0 through the whole book.
  IntColumn get paragraph => integer()();

  TextColumn get content => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, position};

  /// The rows are kept in the order of their key: a book is read from one end to the other.
  @override
  bool get withoutRowId => true;
}
