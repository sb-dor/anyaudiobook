import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:book_reader/src/book_problem.dart';

/// The most one entry may unpack to. The longest books are a few megabytes of text; an FB2 carries
/// its pictures inside and reaches tens of megabytes.
const int maxEntryBytes = 64 << 20;

/// The most all the entries read from one book may unpack to together.
const int maxUnpackedBytes = 128 << 20;

bool isZip(Uint8List bytes) =>
    bytes.length >= 4 && bytes[0] == 0x50 && bytes[1] == 0x4B && bytes[2] == 3 && bytes[3] == 4;

/// The longest name, and the most names, taken from the headers before the entries: a few
/// kilobytes of a book hold a handful of short ones.
const int _maxNameBytes = 1024;
const int _maxNames = 1000;

/// The names of the entries of the zip that starts with [bytes]: from its directory when [bytes]
/// are the whole file, else from the headers before the entries in sight.
Set<String> zipNames(Uint8List bytes) {
  final directory = <String>[for (final header in _directory(bytes)) header.filename];
  return <String>{
    for (final name in directory.isNotEmpty ? directory : _localNames(bytes))
      if (!_isAddedBySystem(name)) name,
  };
}

List<String> _localNames(Uint8List bytes) {
  final names = <String>[];
  final data = ByteData.sublistView(bytes);
  var i = 0;
  while (i + 30 <= bytes.length && names.length < _maxNames) {
    if (data.getUint32(i, Endian.little) != ZipFile.zipSignature) {
      i++;
      continue;
    }
    final length = data.getUint16(i + 26, Endian.little);
    final end = i + 30 + length;
    if (length > _maxNameBytes || end > bytes.length) {
      i += 30;
      continue;
    }
    names.add(utf8.decode(Uint8List.sublistView(bytes, i + 30, end), allowMalformed: true));
    i = end;
  }
  return names;
}

/// What macOS puts beside the files it zips, under the same names: `__MACOSX/` and `._*`.
bool _isAddedBySystem(String name) =>
    name.startsWith('__MACOSX/') || name.substring(name.lastIndexOf('/') + 1).startsWith('._');

List<ZipFileHeader> _directory(Uint8List bytes) {
  try {
    return (ZipDirectory()..read(InputMemoryStream(bytes))).fileHeaders;
    // The parser of another package on a broken file: whatever it throws, the file is the cause.
  } on Object {
    return const <ZipFileHeader>[];
  }
}

/// Where [path] leads inside an archive: never out of it.
String _normalize(String path) {
  final parts = <String>[];
  for (final part in path.replaceAll(r'\', '/').split('/')) {
    if (part == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (part != '' && part != '.') {
      parts.add(part);
    }
  }
  return parts.join('/');
}

final RegExp _escapes = RegExp('(%[0-9A-Fa-f]{2})+');

/// [text] with its percent escapes decoded; a `%` that starts none stays.
String _unescape(String text) => text.replaceAllMapped(
  _escapes,
  (match) => utf8.decode(<int>[
    for (final code in match[0]!.split('%').skip(1)) int.parse(code, radix: 16),
  ], allowMalformed: true),
);

/// A book packed in a zip, read in memory: nothing is ever written to disk, and no entry unpacks
/// to more than the limits above.
final class ZipBook {
  /// Throws [BookProblemException] for a file that is no whole zip.
  factory ZipBook.open(Uint8List bytes) {
    final entries = <String, ZipFile>{};
    for (final header in _directory(bytes)) {
      final file = header.file;
      final name = header.filename;
      if (file != null && !name.endsWith('/') && !_isAddedBySystem(name)) {
        entries[_normalize(name)] = file;
      }
    }
    if (entries.isEmpty) throw const BookProblemException(BookProblem.damaged);
    return ZipBook._(entries);
  }

  ZipBook._(this._entries)
    : _lowerCase = <String, String>{for (final name in _entries.keys) name.toLowerCase(): name};

  final Map<String, ZipFile> _entries;
  final Map<String, String> _lowerCase;
  final Map<String, Uint8List> _read = <String, Uint8List>{};
  int _unpacked = 0;

  Iterable<String> get names => _entries.keys;

  /// The name of the entry [href] points at from the folder of the entry [from], or `null`. The
  /// fragment is ignored; escapes and a different case are forgiven.
  String? find(String href, {String from = ''}) {
    final path = href.split('#').first;
    final folder = from.substring(0, from.lastIndexOf('/') + 1);
    for (final written in <String>[_unescape(path), path]) {
      final name = _normalize(written.startsWith('/') ? written : '$folder$written');
      if (_entries.containsKey(name)) return name;
      if (_lowerCase[name.toLowerCase()] case final String other) return other;
    }
    return null;
  }

  /// What the entry [name], as [find] gives it, unpacks to; `null` when there is none.
  Uint8List? read(String name) {
    if (_read[name] case final Uint8List content) return content;
    final file = _entries[name];
    if (file == null) return null;
    if (file.flags & 1 != 0) throw const BookProblemException(BookProblem.locked);

    // The size the zip claims is checked first, then the unpacking stops at that size.
    final size = file.uncompressedSize;
    if (size < 0 || size > maxEntryBytes || _unpacked + size > maxUnpackedBytes) {
      throw const BookProblemException(BookProblem.damaged);
    }
    final output = OutputMemoryStream(size: size == 0 ? null : size);
    try {
      file
        ..throwOnError = true
        ..decompress(output);
      // As in [_directory].
    } on Object {
      throw const BookProblemException(BookProblem.damaged);
    }
    _unpacked += output.length;
    return _read[name] = output.getBytes();
  }
}
