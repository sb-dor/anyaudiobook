import 'package:anyaudiobook/book_adding/models/prepared_book.dart';

/// How far the reading of a chosen file is.
sealed class BookAddingProgress {
  const BookAddingProgress();
}

/// The file is being read.
final class BookAddingReading extends BookAddingProgress {
  const BookAddingReading({required this.done, required this.total});

  /// Pages of a PDF read so far.
  final int done;

  /// The pages of a PDF; `null` when there is no telling how much is left.
  final int? total;
}

/// The book is read and can be saved.
final class BookAddingReady extends BookAddingProgress {
  const BookAddingReady(this.book);

  final PreparedBook book;
}

/// The same file is in the library already.
final class BookAddingAlreadyAdded extends BookAddingProgress {
  const BookAddingAlreadyAdded(this.bookId);

  final int bookId;
}
