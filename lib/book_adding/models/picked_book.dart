/// A file the user chose to add as a book.
final class PickedBook {
  const PickedBook({required this.path, required this.name});

  /// Where it can be read: the user's own file, or a copy made for the app.
  final String path;

  /// The name of the file with its ending.
  final String name;
}
