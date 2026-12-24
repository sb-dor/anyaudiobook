import 'dart:convert';
import 'dart:typed_data';

/// A line of a [pdfBytes] page: its text, [x] and [y] of its baseline from the bottom left corner
/// of the page as it is shown, in points, and the size of its type.
final class PdfTestLine {
  const PdfTestLine(this.x, this.y, this.text, [this.size = 12]);

  final double x;
  final double y;
  final String text;
  final double size;
}

/// A line of the outline: what it says, the page it points at (from 0) and the lines under it.
final class PdfTestEntry {
  const PdfTestEntry(this.title, this.page, [this.entries = const []]);

  final String title;
  final int page;
  final List<PdfTestEntry> entries;
}

/// A PDF written as text, its pages 400 by 600 points, in Helvetica. Only ASCII text; other
/// characters of WinAnsi are written as PDF escapes, `\227` for a dash.
///
/// [rotate] turns every page by 90, 180 or 270 degrees: the lines are then drawn turned the other way, to stand upright on
/// the page as it is shown. [locked] asks for a password that no one has.
Uint8List pdfBytes(
  List<List<PdfTestLine>> pages, {
  List<PdfTestEntry> outline = const [],
  int rotate = 0,
  bool locked = false,
}) {
  final objects = <int, String>{};
  var next = 4;
  final pageIds = <int>[];
  for (final lines in pages) {
    final page = next++;
    final content = next++;
    pageIds.add(page);
    final stream = [
      for (final PdfTestLine(:x, :y, :text, :size) in lines)
        // The matrix that turns the text back; turned a quarter, the page is shown 600 wide.
        'BT /F1 $size Tf ${switch (rotate) {
          90 => '0 1 -1 0 ${400 - y} $x',
          180 => '-1 0 0 -1 ${400 - x} ${600 - y}',
          270 => '0 -1 1 0 $y ${600 - x}',
          _ => '1 0 0 1 $x $y',
        }} Tm ($text) Tj ET',
    ].join('\n');
    objects[page] =
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 400 600] /Rotate $rotate '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents $content 0 R >>';
    objects[content] = '<< /Length ${stream.length} >>\nstream\n$stream\nendstream';
  }

  /// Writes [entries] under [parent]; the first and the last of them.
  (int, int) write(List<PdfTestEntry> entries, int parent) {
    final ids = [for (final _ in entries) next++];
    for (final (index, PdfTestEntry(:title, :page, entries: children)) in entries.indexed) {
      final below = children.isEmpty ? null : write(children, ids[index]);
      objects[ids[index]] = [
        '<< /Title ($title) /Parent $parent 0 R /Dest [${pageIds[page]} 0 R /Fit]',
        if (index > 0) '/Prev ${ids[index - 1]} 0 R',
        if (index + 1 < ids.length) '/Next ${ids[index + 1]} 0 R',
        if (below case (final first, final last)?) '/First $first 0 R /Last $last 0 R /Count -1',
        '>>',
      ].join(' ');
    }
    return (ids.first, ids.last);
  }

  var outlines = '';
  if (outline.isNotEmpty) {
    final root = next++;
    final (first, last) = write(outline, root);
    objects[root] = '<< /Type /Outlines /First $first 0 R /Last $last 0 R >>';
    outlines = ' /Outlines $root 0 R';
  }
  objects[1] = '<< /Type /Catalog /Pages 2 0 R$outlines >>';
  objects[2] =
      '<< /Type /Pages /Kids [${pageIds.map((id) => '$id 0 R').join(' ')}] '
      '/Count ${pageIds.length} >>';
  objects[3] =
      '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>';
  var encrypt = '';
  if (locked) {
    final id = next++;
    // Keys that match no password: the document never opens, so nothing need be encrypted.
    final key = '<${'5a' * 32}>';
    objects[id] = '<< /Filter /Standard /V 1 /R 2 /O $key /U $key /P -4 >>';
    encrypt = ' /Encrypt $id 0 R /ID [<00112233> <00112233>]';
  }

  final buffer = StringBuffer('%PDF-1.7\n');
  final offsets = <int>[];
  for (var id = 1; id < next; id++) {
    offsets.add(buffer.length);
    buffer.write('$id 0 obj\n${objects[id]}\nendobj\n');
  }
  final table = buffer.length;
  buffer.write('xref\n0 $next\n0000000000 65535 f \n');
  for (final offset in offsets) {
    buffer.write('${'$offset'.padLeft(10, '0')} 00000 n \n');
  }
  buffer.write('trailer\n<< /Size $next /Root 1 0 R$encrypt >>\nstartxref\n$table\n%%EOF\n');
  return ascii.encode(buffer.toString());
}
