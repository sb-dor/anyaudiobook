import 'dart:convert';
import 'dart:typed_data';

import 'package:enough_convert/enough_convert.dart';

/// The single-byte encodings a book may declare.
const Map<String, Encoding> _declarable = <String, Encoding>{
  'windows-1250': Windows1250Codec(allowInvalid: true),
  'windows-1251': Windows1251Codec(allowInvalid: true),
  'cp1251': Windows1251Codec(allowInvalid: true),
  'windows-1252': Windows1252Codec(allowInvalid: true),
  // Files that call themselves Latin-1 are written with the quotes and dashes of Windows-1252.
  'iso-8859-1': Windows1252Codec(allowInvalid: true),
  'iso-8859-5': Latin5Codec(allowInvalid: true),
  'koi8-r': Koi8rCodec(allowInvalid: true),
  'koi8-u': Koi8uCodec(allowInvalid: true),
};

final RegExp _declaration = RegExp('^\\s*<\\?xml[^>]*?encoding\\s*=\\s*["\']([A-Za-z0-9_-]+)["\']');

/// [bytes] in a single-byte [encoding]. A zero byte, which the decoders of `enough_convert` crash
/// on, is read as a space.
String _singleByte(Encoding encoding, Uint8List bytes) => encoding.decode(
  bytes.contains(0)
      ? Uint8List.fromList(<int>[
          for (final byte in bytes)
            if (byte == 0) 0x20 else byte,
        ])
      : bytes,
);

/// The text of [bytes] that start with a mark of UTF-8 or UTF-16, without it; `null` with none.
String? decodeByMark(Uint8List bytes) {
  if (bytes case [0xEF, 0xBB, 0xBF, ...]) {
    return utf8.decode(Uint8List.sublistView(bytes, 3), allowMalformed: true);
  }
  if (bytes case [0xFF, 0xFE, ...]) return _utf16(bytes, Endian.little, 2);
  if (bytes case [0xFE, 0xFF, ...]) return _utf16(bytes, Endian.big, 2);
  return null;
}

/// [bytes] as UTF-8, else as Windows-1251.
///
/// A stray byte or a cut last letter leaves a UTF-8 text what it is: strays are let through when
/// they are under one in a hundred characters and fewer than the letters that are good UTF-8 of
/// several bytes. A single-byte text with a few dashes and quotes has none of those.
String _utf8OrWindows1251(Uint8List bytes) {
  final text = utf8.decode(bytes, allowMalformed: true);
  var strays = 0;
  var multibyte = 0;
  for (final unit in text.codeUnits) {
    if (unit == 0xFFFD) {
      strays++;
    } else if (unit > 0x7F) {
      multibyte++;
    }
  }
  return strays == 0 || (strays * 100 <= text.length && multibyte > strays)
      ? text
      : _singleByte(const Windows1251Codec(allowInvalid: true), bytes);
}

/// The text of a plain text file: by its mark, else UTF-8, else Windows-1251.
String decodeText(Uint8List bytes) => decodeByMark(bytes) ?? _utf8OrWindows1251(bytes);

/// The text of an XML file: by its mark, else by the encoding it declares, else as a plain text.
String decodeXml(Uint8List bytes) {
  if (decodeByMark(bytes) case final String text) return text;
  if (bytes case [0x3C, 0, ...]) return _utf16(bytes, Endian.little, 0);
  if (bytes case [0, 0x3C, ...]) return _utf16(bytes, Endian.big, 0);

  final head = String.fromCharCodes(bytes, 0, bytes.length < 200 ? bytes.length : 200);
  final declared = _declaration.firstMatch(head)?.group(1)?.toLowerCase();
  if (_declarable[declared] case final Encoding encoding) return _singleByte(encoding, bytes);

  return _utf8OrWindows1251(bytes);
}

String _utf16(Uint8List bytes, Endian endian, int offset) {
  final data = ByteData.sublistView(bytes, offset);
  final units = Uint16List(data.lengthInBytes ~/ 2);
  for (var i = 0; i < units.length; i++) {
    units[i] = data.getUint16(i * 2, endian);
  }
  return String.fromCharCodes(units);
}
