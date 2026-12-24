import 'package:database/src/books_table.dart';
import 'package:drift/drift.dart';

/// The chapters of a book, in its order.
class Chapters extends Table {
  IntColumn get bookId => integer().references(Books, #id, onDelete: KeyAction.cascade)();

  /// Counted from 0 in the book.
  IntColumn get position => integer()();

  TextColumn get title => text()();

  /// Whether [title] is read aloud: it is then the first sentence of the chapter.
  BoolColumn get titleSpoken => boolean()();

  /// The position of its first sentence in the book.
  IntColumn get firstSentence => integer()();

  IntColumn get sentenceCount => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{bookId, position};
}
