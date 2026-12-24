// Markup is joined without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings, prefer_interpolation_to_compose_strings

import 'dart:typed_data';

import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

BookText read(Uint8List bytes) => readBook(bytes, BookFormat.docx, fileName: 'My draft.docx');

void main() {
  group('DOCX', () {
    test('starts a chapter at each Heading 1', () {
      final book = read(
        docx(
          paragraph('One', style: 'Heading1') +
              paragraph('First.') +
              paragraph('Two', style: 'Heading1') +
              paragraph('Second.'),
          title: 'The Draft',
        ),
      );
      expect(book.title, 'The Draft');
      expect(book.language, 'en');
      expect(titles(book), ['One', 'Two']);
      expect(sentencesOf(book.chapters[0]), ['One', 'First.']);
      expect(book.chapters[0].titleSpoken, isTrue);
    });

    test('is one chapter without headings, named by the file', () {
      final book = read(docx(paragraph('First.') + paragraph('Second.', style: 'Heading2')));
      expect(book.title, 'My draft');
      expect(titles(book), ['My draft']);
      expect(book.chapters.single.titleSpoken, isFalse);
      expect(sentencesOf(book.chapters.single), ['First.', 'Second.']);
    });

    test('knows a heading by its localised name or its outline level', () {
      final book = read(
        docx(
          paragraph('Один', style: '1') +
              paragraph('Раз.') +
              paragraph('Два', style: 'a3') +
              paragraph('Два.') +
              '<w:p><w:pPr><w:outlineLvl w:val="0"/></w:pPr><w:r><w:t>Три</w:t></w:r></w:p>' +
              paragraph('Три.'),
          styles: {'1': 'heading 1', 'a3': 'Заголовок 1'},
        ),
      );
      expect(titles(book), ['Один', 'Два', 'Три']);
    });

    test('takes a style based on Heading 1 for one, unless it has its own level', () {
      const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
      String style(String id, String inside) => '<w:style w:styleId="$id">$inside</w:style>';
      String basedOn(String id) => '<w:basedOn w:val="$id"/>';
      final bytes = zip({
        'word/document.xml':
            '<w:document $w><w:body>'
            '${paragraph('One', style: 'child')}${paragraph('First.')}'
            '${paragraph('Two', style: 'grandchild')}${paragraph('Second.')}'
            '${paragraph('Sub', style: 'lower')}${paragraph('Third.', style: 'loop')}'
            '</w:body></w:document>',
        'word/styles.xml':
            '<w:styles $w>'
            '${style('h', '<w:name w:val="heading 1"/>')}'
            '${style('child', basedOn('h'))}'
            '${style('grandchild', basedOn('child'))}'
            '${style('lower', '${basedOn('h')}<w:pPr><w:outlineLvl w:val="1"/></w:pPr>')}'
            '${style('loop', basedOn('loop'))}'
            '</w:styles>',
      });
      expect(titles(read(bytes)), ['One', 'Two']);
    });

    test('joins the runs of a paragraph, keeps tabs, breaks, tables and links', () {
      final book = read(
        docx(
          '<w:p><w:r><w:t>Hy</w:t></w:r><w:r><w:t>phen</w:t><w:noBreakHyphen/><w:t>ated</w:t>'
          '<w:tab/><w:t>and</w:t><w:br/><w:t>broken</w:t></w:r>'
          '<w:hyperlink><w:r><w:t xml:space="preserve"> link.</w:t></w:r></w:hyperlink></w:p>'
          '<w:tbl><w:tr><w:tc>${paragraph('Cell.')}</w:tc></w:tr></w:tbl>'
          '<w:sdt><w:sdtContent>${paragraph('Boxed.')}</w:sdtContent></w:sdt>',
        ),
      );
      expect(book.chapters.single.paragraphs, [
        ['Hyphen-ated and broken link.'],
        ['Cell.'],
        ['Boxed.'],
      ]);
    });

    test('leaves out deleted and moved text, and field codes', () {
      final book = read(
        docx(
          '<w:p><w:r><w:t>Kept</w:t></w:r>'
          '<w:del><w:r><w:delText>gone</w:delText><w:tab/></w:r></w:del>'
          '<w:moveFrom><w:r><w:t>moved</w:t></w:r></w:moveFrom>'
          '<w:r><w:instrText>PAGE</w:instrText></w:r>'
          '<w:ins><w:r><w:t>.</w:t></w:r></w:ins></w:p>',
        ),
      );
      expect(sentencesOf(book.chapters.single), ['Kept.']);
    });

    test('reads a text box once, after its paragraph', () {
      final box = '<w:txbxContent>${paragraph('In the box.')}</w:txbxContent>';
      final book = read(
        docx(
          '<w:p><w:r><mc:AlternateContent xmlns:mc="urn:mc"><mc:Choice>$box</mc:Choice>'
          '<mc:Fallback>$box</mc:Fallback></mc:AlternateContent></w:r>'
          '<w:r><w:t>Outside.</w:t></w:r></w:p>',
        ),
      );
      expect(sentencesOf(book.chapters.single), ['Outside.', 'In the box.']);
    });

    test('speaks a title once, and a paragraph that says the same', () {
      final book = read(
        docx(paragraph('One', style: 'Heading1') + paragraph('One.') + paragraph('Go.')),
      );
      expect(book.chapters.single.paragraphs, [
        ['One'],
        ['One.'],
        ['Go.'],
      ]);
    });

    test('reads a document whose every paragraph is a heading', () {
      final book = read(
        docx(paragraph('One.', style: 'Heading1') + paragraph('Two.', style: 'Heading1')),
      );
      expect(titles(book), ['My draft']);
      expect(sentencesOf(book.chapters.single), ['One.', 'Two.']);
    });

    test('finds the document where the package says it is', () {
      const w = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"';
      final bytes = zip({
        '[Content_Types].xml': '<Types/>',
        '_rels/.rels':
            '<Relationships><Relationship Id="rId1" Target="/word/document2.xml" '
            'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/'
            'officeDocument"/></Relationships>',
        'word/document2.xml':
            '<w:document $w><w:body>${paragraph('One', style: 'h')}${paragraph('Go.')}'
            '</w:body></w:document>',
        'word/styles.xml':
            '<w:styles $w><w:style w:styleId="h"><w:name w:val="heading 1"/></w:style></w:styles>',
      });
      expect(bookFormat(bytes, 'zip'), BookFormat.docx);
      expect(titles(read(bytes)), ['One']);
    });

    test('says damaged for a cut zip and a zip without a document', () {
      final bytes = docx(paragraph('Text.'));
      for (final broken in [
        Uint8List.sublistView(bytes, 0, bytes.length ~/ 2),
        zip({'[Content_Types].xml': '<Types/>'}),
        zip({'word/document.xml': '<w:document>'}),
      ]) {
        expect(() => read(broken), throwsProblem(BookProblem.damaged));
      }
    });

    test('says locked for a zip with a password', () {
      final bytes = docx(paragraph('Text.'));
      final data = ByteData.sublistView(bytes);
      for (var i = 0; i + 4 < bytes.length; i++) {
        final offset = switch (data.getUint32(i, Endian.little)) {
          0x04034b50 => 6,
          0x02014b50 => 8,
          _ => null,
        };
        if (offset != null) {
          data.setUint16(i + offset, data.getUint16(i + offset, Endian.little) | 1, Endian.little);
        }
      }
      expect(() => read(bytes), throwsProblem(BookProblem.locked));
    });

    test('says no text for empty paragraphs', () {
      expect(
        () => read(docx('${paragraph('   ')}<w:p/>${paragraph('', style: 'Heading1')}')),
        throwsProblem(BookProblem.noText),
      );
    });
  });
}
