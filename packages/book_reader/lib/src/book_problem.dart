/// Why a book file cannot be read.
enum BookProblem { photosOfPages, locked, unknownKind, damaged, noText }

/// A file that cannot be read aloud: the fault of the file, not of the app.
///
/// It carries nothing from the file, so that no book text reaches a log.
final class BookProblemException implements Exception {
  const BookProblemException(this.problem);

  final BookProblem problem;

  @override
  String toString() => 'BookProblemException(${problem.name})';
}
