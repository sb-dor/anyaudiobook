import 'package:book_reader/book_reader.dart';

/// A book that has been read from its file and is not in the library yet.
final class PreparedBook {
  const PreparedBook({required this.text, required this.sourceHash, required this.format});

  final BookText text;

  /// The SHA-256 of the file, in hexadecimal.
  final String sourceHash;

  final BookFormat format;
}
