import 'dart:io';

/// What a piece that has arrived turned out to be.
enum PieceArrival {
  /// The piece that was asked for.
  right,

  /// The whole file: the server does not send parts.
  whole,

  /// Something else; it has been deleted.
  wrong,
}

/// A file that arrives in pieces, each a file of its own, named by its number after the path.
///
/// What stands on the disk is the only record of what has arrived, so nothing can disagree with it
/// after a crash. The first piece grows into the whole file: the others are added to it in order,
/// and each is deleted once it is in. Its length tells how many are, whenever the app is killed, and
/// no more room is needed than for the file and one piece. It also keeps the mark that leaves it
/// out of the backups of iOS, which the first piece came with.
final class PiecedFile {
  /// The pieces of a file of [bytes] stand at [path], with `.0`, `.1` and so on behind it.
  const PiecedFile({required this._path, required this.bytes, required this._pieceBytes});

  final String _path;
  final int bytes;
  final int _pieceBytes;

  int get count => (bytes / _pieceBytes).ceil();

  File get _first => pieceAt(0);

  File pieceAt(int index) => File('$_path.$index');

  /// The first byte of the piece [index] and its last.
  (int, int) rangeOf(int index) {
    final start = index * _pieceBytes;
    return (start, start + lengthOf(index) - 1);
  }

  int lengthOf(int index) => index == count - 1 ? bytes - index * _pieceBytes : _pieceBytes;

  /// The numbers of the pieces that are not here. Deletes what is no whole piece.
  Future<Set<int>> missing() async {
    final joined = await _joined();
    final missing = <int>{};
    for (var index = 0; index < count; index++) {
      final piece = pieceAt(index);
      if (index < joined) {
        // Killed after it was added and before it was deleted.
        if (index > 0) await _delete(piece);
      } else if (await _lengthOf(piece) != lengthOf(index)) {
        await _delete(piece);
        missing.add(index);
      }
    }
    return missing;
  }

  /// How many pieces are in the first one. Cuts off a piece that was being added.
  Future<int> _joined() async {
    final length = await _lengthOf(_first);
    if (length == bytes) return count;
    final joined = length > bytes ? 0 : length ~/ _pieceBytes;
    if (length == joined * _pieceBytes) return joined;
    if (joined == 0) {
      await _delete(_first);
      return 0;
    }
    final file = await _first.open(mode: FileMode.append);
    try {
      await file.truncate(joined * _pieceBytes);
    } finally {
      await file.close();
    }
    return joined;
  }

  /// Whether the piece [index] has arrived and is not added yet.
  Future<bool> isHere(int index) async => await _lengthOf(pieceAt(index)) == lengthOf(index);

  /// Looks at the piece [index] the downloader has just put in its place.
  Future<PieceArrival> accept(int index) async {
    final piece = pieceAt(index);
    final length = await _lengthOf(piece);
    if (length == lengthOf(index)) return PieceArrival.right;
    if (length == bytes) {
      await piece.rename(_first.path);
      return PieceArrival.whole;
    }
    await _delete(piece);
    return PieceArrival.wrong;
  }

  /// Puts the pieces together, once none is [missing], and the file at [place].
  Future<void> joinTo(String place) async {
    final joined = await _joined();
    if (joined < count) {
      final file = await _first.open(mode: FileMode.append);
      try {
        for (var index = joined; index < count; index++) {
          final piece = pieceAt(index);
          await for (final part in piece.openRead()) {
            await file.writeFrom(part);
          }
          // On the disk before the piece goes.
          await file.flush();
          await piece.delete();
        }
      } finally {
        await file.close();
      }
    }
    // It may have come whole, after some of its pieces.
    for (var index = 1; index < count; index++) {
      await _delete(pieceAt(index));
    }
    await File(place).parent.create(recursive: true);
    await _first.rename(place);
  }
}

/// The length of [file], 0 when there is none.
Future<int> _lengthOf(File file) async {
  final stat = await FileStat.stat(file.path);
  return stat.type == FileSystemEntityType.file ? stat.size : 0;
}

Future<void> _delete(File file) async {
  try {
    await file.delete();
  } on PathNotFoundException {
    // There was nothing to delete.
  }
}
