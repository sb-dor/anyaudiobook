// Markup is joined without spaces.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:typed_data';

import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

import 'book_files.dart';

BookText read(Uint8List bytes) => readBook(bytes, BookFormat.epub, fileName: 'book.epub');

String page(String heading, String text) => xhtml('<h1>$heading</h1><p>$text</p>');

String ncx(String points) =>
    '<?xml version="1.0"?><!DOCTYPE ncx PUBLIC "-//NISO//DTD ncx 2005-1//EN" '
    '"http://www.daisy.org/z3986/2005/ncx-2005-1.dtd">'
    '<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">'
    '<navMap>$points</navMap></ncx>';

String navPoint(String src, String label, [String children = '']) =>
    '<navPoint><navLabel><text>$label</text></navLabel><content src="$src"/>$children</navPoint>';

/// `META-INF/encryption.xml` for [uri].
String encryption(String uri, {String algorithm = 'http://www.w3.org/2001/04/xmlenc#aes256-cbc'}) =>
    '<?xml version="1.0"?><encryption xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
    '<EncryptedData xmlns="http://www.w3.org/2001/04/xmlenc#">'
    '<EncryptionMethod Algorithm="$algorithm"/>'
    '<CipherData><CipherReference URI="$uri"/></CipherData>'
    '</EncryptedData></encryption>';

void main() {
  group('EPUB', () {
    final two = {'one.xhtml': page('One', 'First.'), 'two.xhtml': page('Two', 'Second.')};

    test('reads the metadata and the chapters its nav names', () {
      final book = read(
        epub(
          documents: two,
          toc: nav(navItem('one.xhtml', 'The first') + navItem('two.xhtml', 'The second')),
        ),
      );
      expect(book.title, 'The Book');
      expect(book.author, 'Jane Doe');
      expect(book.language, 'en');
      expect(titles(book), ['The first', 'The second']);
      expect(sentencesOf(book.chapters[0]), ['The first', 'One', 'First.']);
    });

    test('reads the chapters an EPUB 2 ncx names', () {
      final book = read(
        epub(documents: two, ncx: ncx(navPoint('one.xhtml', 'A') + navPoint('two.xhtml', 'B'))),
      );
      expect(titles(book), ['A', 'B']);
    });

    test('takes the reading order without a table of contents, titled by headings', () {
      final book = read(
        epub(
          documents: {
            'cover.xhtml': xhtml('<div><img src="c.jpg"/></div>'),
            ...two,
            'three.xhtml': xhtml('<p>Third.</p>'),
          },
        ),
      );
      expect(titles(book), ['One', 'Two', 'Part 3']);
      expect(sentencesOf(book.chapters[0]), ['One', 'First.']);
      expect(book.chapters.last.titleSpoken, isFalse);
    });

    test('splits one file at the anchors of the table', () {
      final book = read(
        epub(
          documents: {
            'all.xhtml': xhtml(
              '<p>Before.</p><h2 id="a">A</h2><p id="note">First.</p>'
              '<p><a name="b"></a>B</p><p>Second.</p>',
            ),
          },
          toc: nav(navItem('all.xhtml#a', 'A') + navItem('all.xhtml#b', 'B')),
        ),
      );
      expect(titles(book), ['The Book', 'A', 'B']);
      expect(sentencesOf(book.chapters[0]), ['Before.']);
      expect(sentencesOf(book.chapters[1]), ['A', 'First.']);
      expect(sentencesOf(book.chapters[2]), ['B', 'Second.']);
    });

    test('runs a chapter on across files until the next entry', () {
      final book = read(epub(documents: two, toc: nav(navItem('one.xhtml', 'One'))));
      expect(titles(book), ['One']);
      expect(sentencesOf(book.chapters.single), ['One', 'First.', 'Two', 'Second.']);
    });

    test('takes the top level of nested lists, or the level below a single root', () {
      final documents = {...two, 'sub.xhtml': page('Sub', 'Third.')};
      final nested =
          navItem('one.xhtml', 'One', navItem('sub.xhtml', 'Sub')) + navItem('two.xhtml', 'Two');
      final order = ['c0', 'c2', 'c1'];
      expect(titles(read(epub(documents: documents, spine: order, toc: nav(nested)))), [
        'One',
        'Two',
      ]);
      final rooted = navItem(
        'one.xhtml',
        'The Book',
        navItem('sub.xhtml', 'Sub') + navItem('two.xhtml', 'Two'),
      );
      expect(titles(read(epub(documents: documents, spine: order, toc: nav(rooted)))), [
        'The Book',
        'Sub',
        'Two',
      ]);
    });

    test('splits a very long part into its chapters', () {
      final long = xhtml('<p>${'It rained all day. ' * 6000}</p>');
      final book = read(
        epub(
          documents: {'part.xhtml': page('Part', 'x.'), 'a.xhtml': long, 'b.xhtml': long},
          toc: nav(
            navItem('part.xhtml', 'Part I', navItem('a.xhtml', 'A') + navItem('b.xhtml', 'B')) +
                navItem('b.xhtml#end', 'End'),
          ),
        ),
      );
      expect(titles(book), ['Part I', 'A', 'B']);
    });

    test('keeps scripts, styles, hidden pages and footnotes out', () {
      final book = read(
        epub(
          documents: {
            'one.xhtml': xhtml(
              '<script>var x = "no";</script><style>p { }</style>'
              '<p>Yes<a epub:type="noteref" href="#n">1</a>.</p>'
              '<aside epub:type="footnote" id="n"><p>A footnote.</p></aside>'
              '<nav><ol><li>Contents</li></ol></nav>',
              head: '<script>no()</script><style>no</style>',
            ),
            'popup.xhtml': page('Popup', 'No.'),
          },
          spine: ['c0', 'c1?'],
        ),
      );
      expect(book.chapters.single.paragraphs, [
        ['Yes.'],
      ]);
    });

    test('reads list items, quotes, table cells and line breaks as paragraphs', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml': xhtml(
              '<ul><li>One</li><li>Two</li></ul><blockquote>Three</blockquote>'
              '<table><tr><td>Four</td><td>Five</td></tr></table>'
              '<div>Six<br/>Seven <span>and <em>a</em>half</span></div>',
            ),
          },
        ),
      );
      expect(sentencesOf(book.chapters.single), [
        'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven and ahalf', //
      ]);
    });

    test('speaks a title once, also when the text repeats it over two headings', () {
      final book = read(
        epub(
          documents: {'a.xhtml': xhtml('<h1>CHAPTER 1</h1><h2>The Start</h2><p>Go.</p>')},
          toc: nav(navItem('a.xhtml', 'Chapter 1: The Start')),
        ),
      );
      expect(book.chapters.single.paragraphs, [
        ['Chapter 1: The Start'],
        ['Go.'],
      ]);
    });

    test('finds files in a subfolder, under other prefixes, cases, spaces and escapes', () {
      final bytes = zip({
        'mimetype': 'application/epub+zip',
        'META-INF/container.xml': container('OEBPS/book.opf'),
        'OEBPS/book.opf':
            '<?xml version="1.0"?><opf:package xmlns:opf="http://www.idpf.org/2007/opf">'
            '<opf:metadata><title>Sub</title></opf:metadata><opf:manifest>'
            '<opf:item id="a" href="Text/My%20One.XHTML" media-type="application/xhtml+xml"/>'
            r'<opf:item id="b" href="../OEBPS/text\two%.xhtml" media-type="application/xhtml+xml"/>'
            '<opf:item id="c" href="/OEBPS/Text/three.xhtml" media-type="application/xhtml+xml"/>'
            '<opf:item id="nav" href="Toc/nav.xhtml" media-type="application/xhtml+xml" '
            'properties="nav"/></opf:manifest>'
            '<opf:spine><opf:itemref idref="a"/><opf:itemref idref="b"/><opf:itemref idref="c"/>'
            '</opf:spine></opf:package>',
        'OEBPS/Toc/nav.xhtml': nav(
          navItem('../text/my%20one.xhtml', 'A') +
              navItem('../Text/two%25.xhtml', 'B') +
              navItem('../../../../OEBPS/Text/three.xhtml#nowhere', 'C'),
        ),
        'OEBPS/Text/My One.xhtml': xhtml('<p>First.</p>'),
        'OEBPS/Text/two%.xhtml': xhtml('<p>Second.</p>'),
        'OEBPS/Text/three.xhtml': xhtml('<p>Third.</p>'),
      });
      final book = read(bytes);
      expect(book.title, 'Sub');
      expect(book.author, isNull);
      expect(titles(book), ['A', 'B', 'C']);
      expect(sentencesOf(book.chapters.last), ['C', 'Third.']);
    });

    test('reads a badly made page as HTML', () {
      final book = read(
        epub(
          documents: {'a.xhtml': '<html><body><h1>Sea</h1><p>1 < 2 &nbsp;& more<br><p>Next</body>'},
        ),
      );
      expect(sentencesOf(book.chapters.single), ['Sea', '1 < 2 & more', 'Next']);
    });

    test('reads a long page of HTML with tags it never closes', () {
      final book = read(
        epub(documents: {'a.xhtml': '<body>${'<p>One.<br><img src="a">' * 1000}</body>'}),
      );
      expect(sentencesOf(book.chapters.single), hasLength(1000));
    });

    test('says locked when a chapter is encrypted, not for fonts alone', () {
      for (final uri in ['one.xhtml', 'images/a.png']) {
        expect(
          () => read(epub(documents: two, extra: {'META-INF/encryption.xml': encryption(uri)})),
          throwsProblem(BookProblem.locked),
        );
      }
      for (final xml in [
        encryption('fonts/a.otf', algorithm: 'http://www.idpf.org/2008/embedding'),
        encryption('fonts/a.TTF'),
        encryption('fonts/obfuscated', algorithm: 'http://ns.adobe.com/pdf/enc#RC'),
      ]) {
        final book = read(epub(documents: two, extra: {'META-INF/encryption.xml': xml}));
        expect(titles(book), ['One', 'Two']);
      }
    });

    test('says damaged for a cut zip and a book with no package or pages', () {
      final bytes = epub(documents: two);
      for (final broken in [
        Uint8List.sublistView(bytes, 0, bytes.length ~/ 2),
        utf8Bytes('not a zip'),
        zip({'mimetype': 'application/epub+zip'}),
        epub(documents: two, extra: {'content.opf': '<package>'}),
        epub(documents: two, spine: ['missing']),
      ]) {
        expect(() => read(broken), throwsProblem(BookProblem.damaged));
      }
    });

    test('says damaged for endless nesting, in XML and in bad HTML', () {
      for (final body in [
        '${'<div>' * 100000}x${'</div>' * 100000}',
        '${'<div></span>' * 100000}x',
      ]) {
        expect(
          () => read(epub(documents: {'a.xhtml': xhtml(body)})),
          throwsProblem(BookProblem.damaged),
        );
      }
      final formatting = '<p><b><i><u><s><em>x' * 100000;
      expect(
        () => read(epub(documents: {'a.xhtml': '<body>$formatting'})),
        throwsProblem(BookProblem.damaged),
      );
    });

    test('says damaged, at once, for HTML the parser would never finish', () {
      for (final body in [
        '<p>1 < 2</p><${'a' * 1000000}>x',
        '<p>1 < 2</p><p ${'a' * 1000000}="1">x',
        '<p>1 < 2<table>${'x<i></i>' * 100000}',
      ]) {
        expect(() => read(epub(documents: {'a.xhtml': body})), throwsProblem(BookProblem.damaged));
      }
    });

    test('reads bad HTML with a very long attribute value', () {
      final body = '<p>1 < 2<img src="data:${'A' * 100000}"><p>Next';
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(sentencesOf(book.chapters.single), ['1 < 2', 'Next']);
    });

    test('says damaged for an entry that unpacks to too much', () {
      final bomb = epub(documents: {'a.xhtml': xhtml('<p>${' ' * (65 << 20)}</p>')});
      expect(bomb.length, lessThan(1 << 20));
      expect(() => read(bomb), throwsProblem(BookProblem.damaged));
    });

    test('says damaged for entries that unpack to too much together', () {
      final big = xhtml('<p>${' ' * (50 << 20)}</p>');
      final bomb = epub(documents: {'a.xhtml': big, 'b.xhtml': big, 'c.xhtml': big});
      expect(() => read(bomb), throwsProblem(BookProblem.damaged));
    });

    test('says damaged for an entry larger than it says it is', () {
      final bytes = epub(documents: {'a.xhtml': page('A', 'x ' * 1000)});
      final data = ByteData.sublistView(bytes);
      var patched = 0;
      for (var i = 0; i + 4 < bytes.length; i++) {
        // The chapter's two headers: where its size and its name are written.
        final (size, name) = switch (data.getUint32(i, Endian.little)) {
          0x04034b50 => (22, 30),
          0x02014b50 => (24, 46),
          _ => (0, 0),
        };
        if (size != 0 && String.fromCharCodes(bytes, i + name, i + name + 7) == 'a.xhtml') {
          data.setUint32(i + size, 10, Endian.little);
          patched++;
        }
      }
      expect(patched, 2);
      expect(() => read(bytes), throwsProblem(BookProblem.damaged));
    });

    test('says no text for blank pages', () {
      expect(
        () => read(epub(documents: {'a.xhtml': xhtml('<p> &#160; </p><img/>')})),
        throwsProblem(BookProblem.noText),
      );
    });

    test('takes the declared language, else finds it in the text', () {
      expect(read(epub(documents: two, language: 'de-CH')).language, 'de');
      expect(
        read(epub(documents: {'a.xhtml': xhtml('<p>Шёл дождь.</p>')}, language: '')).language,
        'ru',
      );
    });
  });
}
