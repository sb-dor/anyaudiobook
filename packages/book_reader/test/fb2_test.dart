// Markup is joined without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:typed_data';

import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

BookText read(Uint8List bytes, {String fileName = 'steppe.fb2'}) =>
    readBook(bytes, BookFormat.fb2, fileName: fileName);

BookText readFb2(String body, {String notes = ''}) => read(utf8Bytes(fb2(body, notes: notes)));

String section(String title, String body) =>
    '<section>${title.isEmpty ? '' : '<title><p>$title</p></title>'}$body</section>';

void main() {
  group('FB2', () {
    final twoSections = section('Первая', '<p>Раз.</p>') + section('Вторая', '<p>Два.</p>');

    test('reads the title, author, language and sections', () {
      final book = readFb2(twoSections);
      expect(book.title, 'Степь');
      expect(book.author, 'Антон Чехов');
      expect(book.language, 'ru');
      expect(titles(book), ['Первая', 'Вторая']);
      expect(sentencesOf(book.chapters[0]), ['Первая', 'Раз.']);
      expect(sentencesOf(book.chapters[1]), ['Вторая', 'Два.']);
    });

    test('honours the encoding it declares', () {
      for (final bytes in [
        cp1251(fb2(twoSections, encoding: 'windows-1251')),
        utf16(fb2(twoSections, encoding: 'utf-16')),
        utf16(fb2(twoSections, encoding: 'utf-16'), endian: Endian.big, mark: false),
      ]) {
        expect(titles(read(bytes)), ['Первая', 'Вторая']);
      }
    });

    test('reads a zipped FB2', () {
      expect(titles(read(zip({'book.fb2': fb2(twoSections)}))), ['Первая', 'Вторая']);
    });

    test('leaves out the notes and the marks that point to them', () {
      final book = readFb2(
        section('Первая', '<p>Раз<a l:href="#n1" type="note" l:type="simple">[1]</a>.</p>'),
        notes:
            '<body name="Notes">${section('1', '<p>Сноска.</p>')}</body>'
            '<body name="COMMENTS">${section('1', '<p>Комментарий.</p>')}</body>'
            '<binary id="c.jpg" content-type="image/jpeg">AAAA</binary>',
      );
      expect(titles(book), ['Первая']);
      expect(sentencesOf(book.chapters.single), ['Первая', 'Раз.']);
    });

    test('keeps nested sections, epigraphs and poems in their chapter', () {
      final book = readFb2(
        '<title><p>Антон Чехов</p><p>Степь</p></title>'
        '<epigraph><p>Эпиграф.</p><text-author>Автор</text-author></epigraph>'
        '${section('Первая', '<p><emphasis>Раз</emphasis>ор.</p>${section('Внутри', '<p>Два.</p>')}'
            '<poem><stanza><v>Строка одна,</v><v>строка два.</v></stanza></poem>')}'
        '${section('Вторая', '<empty-line/><subtitle>* * *</subtitle><cite><p>Три.</p></cite>')}',
      );
      // The body title is the author and the name of the book: it is not read.
      expect(titles(book), ['Степь', 'Первая', 'Вторая']);
      expect(book.chapters[0].paragraphs, [
        ['Эпиграф.'],
        ['Автор'],
      ]);
      expect(book.chapters[1].paragraphs, [
        ['Первая'],
        ['Разор.'],
        ['Внутри'],
        ['Два.'],
        ['Строка одна,'],
        ['строка два.'],
      ]);
      expect(sentencesOf(book.chapters[2]), ['Вторая', 'Три.']);
    });

    test('takes the sections of the only section for chapters', () {
      final book = readFb2(section('Степь', '<p>Вступление.</p>$twoSections<p>Конец.</p>'));
      expect(titles(book), ['Степь', 'Первая', 'Вторая']);
      expect(sentencesOf(book.chapters[0]), ['Степь', 'Вступление.']);
      expect(sentencesOf(book.chapters[2]), ['Вторая', 'Два.', 'Конец.']);
    });

    test('keeps all text in the order of the file', () {
      final book = readFb2(
        '<title><p>Степь</p></title>${section('Степь', '$twoSections<p>Подпись.</p>')}'
        '<p>После всего.</p>',
      );
      expect(titles(book), ['Степь', 'Первая', 'Вторая']);
      // The title of the body and that of the section around all the others say the same.
      expect(sentencesOf(book.chapters[0]), ['Степь']);
      expect(sentencesOf(book.chapters.last), ['Вторая', 'Два.', 'Подпись.', 'После всего.']);
    });

    test('names a section with an empty title itself, and does not speak that name', () {
      final book = readFb2(section('  ', '<p>Раз.</p>') + section('', '<p>Два.</p>'));
      expect(titles(book), ['Степь', 'Часть 2']);
      expect(book.chapters.any((chapter) => chapter.titleSpoken), isFalse);
      expect(sentencesOf(book.chapters[0]), ['Раз.']);
    });

    test('speaks a title once, also when the text repeats it', () {
      final book = readFb2(
        '<section><title><p>Глава 1.</p><p>Утро</p></title>'
        '<subtitle>ГЛАВА 1. УТРО</subtitle><p>Раз.</p></section>',
      );
      expect(titles(book), ['Глава 1. Утро']);
      // The title is one sentence, though it has a full stop inside. Its own lines have used it
      // up: the subtitle that says it again is text.
      expect(book.chapters.single.paragraphs, [
        ['Глава 1. Утро'],
        ['ГЛАВА 1.', 'УТРО'],
        ['Раз.'],
      ]);
    });

    test('reads a body without sections as one chapter', () {
      final book = readFb2('<p>Раз.</p>');
      expect(titles(book), ['Степь']);
      expect(book.chapters.single.titleSpoken, isFalse);
    });

    test('reads an FB2 that is not well formed, structure and all', () {
      for (final flaw in [
        '<p>Раз.</section>',
        '<p>Раз.</p><br></section>',
        '<p>Раз.</p><p>1 < 2</p></section>',
        '<p><emphasis>Раз.</p></emphasis></section>',
        '<p>Раз.<empty-line></p></section>',
      ]) {
        final book = read(
          utf8Bytes(
            fb2(
              '<title><p>Степь</p></title>'
              '<section><title><p>Первая</p></title>$flaw'
              '${section('Вторая', '<p>Два.</p>')}',
              notes: '<body name="notes">${section('1', '<p>Сноска.</p>')}</body>',
            ),
          ),
        );
        expect(book.title, 'Степь', reason: flaw);
        expect(book.author, 'Антон Чехов', reason: flaw);
        expect(titles(book), ['Первая', 'Вторая'], reason: flaw);
        expect(sentencesOf(book.chapters[0]).take(2), ['Первая', 'Раз.'], reason: flaw);
        expect(sentencesOf(book.chapters[1]), ['Вторая', 'Два.'], reason: flaw);
      }
    });

    test('reads on after a stray end of the body or the book', () {
      for (final stray in ['</body>', '</FictionBook>']) {
        final book = read(
          utf8Bytes(
            fb2(
              '${section('Первая', '<p>Раз.</p>')}$stray${section('Вторая', '<p>Два.</p>')}',
              notes: '<body name="notes">${section('1', '<p>Сноска.</p>')}</body>',
            ),
          ),
        );
        expect(titles(book), ['Первая', 'Вторая'], reason: stray);
        expect(sentencesOf(book.chapters.last), ['Вторая', 'Два.'], reason: stray);
      }
    });

    test('reads a book that something else is wrapped around', () {
      final book = read(
        utf8Bytes('<x>${fb2(twoSections)}</x>'.replaceAll(RegExp(r'<\?xml[^>]*>'), '')),
      );
      expect(titles(book), ['Первая', 'Вторая']);
    });

    test('reads a long FB2 with a flaw and a small table', () {
      final book = readFb2(
        '<section><table><tr><td>Ячейка.</td></tr></table>'
        '${'<p><emphasis>Да.</emphasis></p>' * 30000}<p>1 < 2</p></section>',
      );
      expect(book.chapters.expand(sentencesOf), hasLength(30002));
    });

    test('reads an FB2 too broken for HTML with its tags stripped, the book still in order', () {
      for (final (broken, lines) in [
        ('<p>Line.</p><empty-line>' * 300, 300),
        ('<table>${'<p><emphasis>Line.</emphasis></p>' * 30000}', 30000),
      ]) {
        final book = readFb2(
          '${section('Первая', '$broken<p>Да<a l:href="#n" type="note">[1]</a>.</p>')}'
          '${section('Вторая', '<p>Два\nслова.</p>')}',
          notes:
              '<body name="notes">${section('1', '<p>Сноска.</p>')}</body>'
              '<binary id="c.jpg">AAAA</binary>',
        );
        expect(book.title, 'Степь');
        expect(book.author, 'Антон Чехов');
        expect(titles(book), ['Первая', 'Вторая']);
        expect(sentencesOf(book.chapters[0]), ['Первая', ...List.filled(lines, 'Line.'), 'Да.']);
        expect(book.chapters[1].paragraphs, [
          ['Вторая'],
          ['Два слова.'],
        ]);
      }
    });

    final long = '<p>${List.filled(10, 'Он шёл.').join(' ')}</p>' * 300;

    test('takes a body title of the name and the author for no chapter, and cuts the book', () {
      final book = readFb2(
        '<title><p>Антон Чехов</p><p>Степь</p></title>${section('Глава', long)}',
      );
      expect(titles(book), ['Часть 1', 'Часть 2']);
      expect(book.chapters.first.paragraphs.take(2), [
        ['Глава'],
        ['Он шёл.', ...List.filled(9, 'Он шёл.')],
      ]);
    });

    test('opens the first chapter that has text with any other body title', () {
      final book = readFb2(
        '<title><p>Сочинения</p></title>${section('Часть первая', '')}'
        '${section('Глава', '<p>Раз.</p>')}${section('', '<p>Два.</p>')}',
      );
      expect(titles(book), ['Часть первая', 'Глава', 'Часть 1']);
      expect(sentencesOf(book.chapters[1]), ['Глава', 'Сочинения', 'Раз.']);
    });

    test('cuts a book whose only chapter with text is long, whatever titles stand beside', () {
      final book = readFb2('${section('Часть первая', '')}${section('', long)}');
      expect(titles(book), ['Часть 1', 'Часть 2']);
      expect(book.chapters.first.paragraphs.first, ['Часть первая']);
      expect(book.chapters.expand(sentencesOf), hasLength(3001));
    });

    test('says a body title once, also after an epigraph', () {
      for (final body in ['', section('Глава', '<p>Раз.</p>')]) {
        final book = readFb2(
          '<epigraph><p>Эпиграф.</p></epigraph><title><p>Пролог</p></title>'
          '${body.isEmpty ? '<p>Раз.</p>' : body}',
        );
        final all = book.chapters.expand(sentencesOf).toList();
        expect(all.where((sentence) => sentence == 'Пролог'), hasLength(1));
      }
    });

    test('keeps the order of an FB2 with its own style elements nested', () {
      final book = readFb2(
        section(
              'Первая',
              '<p>One <style name="a">x <style name="b">y</style> z</style> 1 < 2.</p>',
            ) +
            section('Вторая', '<p>Два.</p>'),
      );
      expect(titles(book), ['Первая', 'Вторая']);
      expect(sentencesOf(book.chapters[0]), ['Первая', 'One x y z 1 < 2.']);
      expect(sentencesOf(book.chapters[1]), ['Вторая', 'Два.']);
    });

    test('keeps the words of a style element in a file read with its tags stripped', () {
      final book = readFb2(
        section(
          'Первая',
          '${'<p>Line.</p><empty-line>' * 300}<p><style name="a">Seen.</style></p>',
        ),
      );
      expect(sentencesOf(book.chapters.single).last, 'Seen.');
    });

    test('loses no more than its paragraph to a note mark that is never closed', () {
      for (final broken in ['', '<empty-line>' * 300]) {
        final book = readFb2(
          section('Первая', '$broken<p>Раз<a l:href="#n" type="note">[1]</p><p>Два.</p>') +
              section('Вторая', '<p>Три<a l:href="#m">.</a></p>'),
        );
        expect(book.chapters.expand(sentencesOf), ['Первая', 'Раз', 'Два.', 'Вторая', 'Три.']);
      }
    });

    test('counts no text for a body title with nothing after it, and reads it in its place', () {
      final long = '<p>${List.filled(10, 'Он шёл.').join(' ')}</p>' * 300;
      final book = read(
        utf8Bytes(fb2(section('Глава', long), notes: '<body><title><p>Конец</p></title></body>')),
      );
      expect(titles(book), ['Часть 1', 'Часть 2']);
      expect(book.chapters.last.paragraphs.last, ['Конец']);
    });

    test('says damaged for what is no FB2 and a cut zip', () {
      final zipped = zip({'book.fb2': fb2(twoSections)});
      expect(
        () => read(Uint8List.sublistView(zipped, 0, zipped.length ~/ 2)),
        throwsProblem(BookProblem.damaged),
      );
      expect(() => read(zip({'a.txt': 'x'})), throwsProblem(BookProblem.damaged));
      expect(() => read(utf8Bytes('<html/>')), throwsProblem(BookProblem.damaged));
    });

    test('reads the text of endless nesting, without a stack overflow', () {
      final deep = '${'<section>' * 100000}<p>Раз.</p>${'</section>' * 100000}';
      expect(readFb2(deep).chapters.expand(sentencesOf), ['Раз.']);
    });

    test('never expands the entities a file declares, nor fetches any', () {
      final bomb = StringBuffer('<!DOCTYPE FictionBook [<!ENTITY a "aaaaaaaaaa">');
      for (var i = 0; i < 9; i++) {
        final name = String.fromCharCode(98 + i);
        bomb.write('<!ENTITY $name "${'&${String.fromCharCode(97 + i)};' * 10}">');
      }
      bomb.write('<!ENTITY x SYSTEM "file:///etc/passwd">]>');
      final text = fb2('<p>&j; &x;</p>').replaceFirst('?>', '?>$bomb');
      final book = read(utf8Bytes(text));
      expect(sentencesOf(book.chapters.single), ['&j; &x;']);
    });

    test('cuts out the document type, whole or broken, in one pass', () {
      final subset =
          '<!DOCTYPE FictionBook [<!-- ] > --><!ENTITY a "]>"> ${'<!ENTITY ' * 100000}]>';
      final book = read(utf8Bytes(fb2('<p>Раз.</p>').replaceFirst('?>', '?>$subset')));
      expect(sentencesOf(book.chapters.single), ['Раз.']);
      for (final broken in [
        '<!DOCTYPE a [${'<!ENTITY ' * 100000}',
        '<a><!DOCTYPE a></a>${'<!DOCTYPE a [<!ENTITY ' * 100000}',
      ]) {
        expect(() => read(utf8Bytes(broken)), throwsProblem(BookProblem.damaged));
      }
    });

    test('says no text for a book of spaces', () {
      expect(() => readFb2(section('', '<p>   </p>')), throwsProblem(BookProblem.noText));
    });
  });
}
