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
      expect(titles(book), ['One', 'Two', 'Part 1']);
      expect(sentencesOf(book.chapters[0]), ['One', 'First.']);
      expect(book.chapters.last.titleSpoken, isFalse);
    });

    test('splits one file at the anchors of the table', () {
      final book = read(
        epub(
          documents: {
            'all.xhtml': xhtml(
              '<p>Before.</p><h2 id="a">A</h2><p id="note">First.</p>'
              '<h3><a name="b"></a>B</h3><p>Second.</p>',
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

    test('goes without a table of contents that cannot be read', () {
      final entry = ncx(navPoint('one.xhtml', 'A'));
      for (final broken in [
        '',
        entry.substring(0, entry.length ~/ 2),
        '<ncx><navMap></ncx>',
        'x',
      ]) {
        for (final book in [
          read(epub(documents: two, ncx: broken)),
          read(epub(documents: two, toc: broken)),
        ]) {
          expect(titles(book), ['One', 'Two'], reason: broken);
        }
      }
    });

    test('goes on to the next table when one is damaged in the zip', () {
      final bytes = epub(documents: two, toc: nav(navItem('one.xhtml', 'A')));
      final data = ByteData.sublistView(bytes);
      for (var i = 0; i + 4 < bytes.length; i++) {
        // The navigation page claims to be far shorter than it is.
        final (size, name) = switch (data.getUint32(i, Endian.little)) {
          0x04034b50 => (22, 30),
          0x02014b50 => (24, 46),
          _ => (0, 0),
        };
        if (size != 0 && String.fromCharCodes(bytes, i + name, i + name + 9) == 'nav.xhtml') {
          data.setUint32(i + size, 10, Endian.little);
        }
      }
      expect(titles(read(bytes)), ['One', 'Two']);
    });

    test('keeps a page aside from the reading order that the table points at', () {
      final book = read(
        epub(
          documents: {
            ...two,
            'extra.xhtml': page('Extra', 'Aside.'),
            'popup.xhtml': page('P', 'No.'),
          },
          spine: ['c0', 'c2?', 'c1', 'c3?'],
          toc: nav(
            navItem('one.xhtml', 'One') +
                navItem('extra.xhtml', 'Extra') +
                navItem('two.xhtml', 'Two'),
          ),
        ),
      );
      expect(titles(book), ['One', 'Extra', 'Two']);
      expect(sentencesOf(book.chapters[1]), ['Extra', 'Aside.']);
      expect(sentencesOf(book.chapters[2]), ['Two', 'Second.']);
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

    test('keeps out what the book hides, in any element, and nothing around it', () {
      for (final name in ['a', 'aside', 'div', 'section', 'p', 'span', 'li', 'h4', 'td']) {
        for (final hidden in ['hidden=""', 'hidden="hidden"', 'hidden="until-found"', 'hidden']) {
          final body =
              '<p>One.</p><$name id="n" $hidden>No <b>word</b> of it.</$name>'
              '<$name>Two.</$name><p>Three.</p>';
          final book = read(epub(documents: {'a.xhtml': xhtml(body)}));
          expect(
            sentencesOf(book.chapters.single).join(' '),
            'One. Two. Three.',
            reason: '$name $hidden',
          );
        }
      }
    });

    test('a note that is not marked is read, unless the book hides it', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml': xhtml(
              '<p>Text.</p><aside id="n1">A note to hear.</aside>'
              '<aside id="n2" hidden="">A note for a tap.</aside>',
            ),
          },
        ),
      );
      expect(sentencesOf(book.chapters.single), ['Text.', 'A note to hear.']);
    });

    test('finds the chapters whose place or whose table is hidden', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml': xhtml(
              '<p>Sea.</p><a id="two" hidden="">2</a><p>Land.</p>'
              '<nav hidden=""><ol><li>No</li></ol></nav>',
            ),
          },
          toc: nav(navItem('a.xhtml', 'One') + navItem('a.xhtml#two', 'Two')),
        ),
      );
      expect(titles(book), ['One', 'Two']);
      expect(sentencesOf(book.chapters.last), ['Two', 'Land.']);
    });

    test('reads list items, quotes and table cells as paragraphs, two breaks as their end', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml': xhtml(
              '<ul><li>One</li><li>Two</li></ul><blockquote>Three</blockquote>'
              '<table><tr><td>Four</td><td>Five</td></tr></table>'
              '<div>Six<br/>Seven <span>and <em>a</em>half</span></div>'
              '<p>Eight<br/> <br/>Nine<span><br/></span><br/>Ten</p>',
            ),
          },
        ),
      );
      expect(sentencesOf(book.chapters.single), [
        'One', 'Two', 'Three', 'Four', 'Five', 'Six Seven and ahalf', 'Eight', 'Nine', 'Ten', //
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

    test('builds titles from their lines, without note marks', () {
      const heading =
          '<h1>Chapter 1<br/>The Start<a epub:type="noteref" href="#n">1</a></h1><p>Go.</p>';
      for (final book in [
        read(
          epub(
            documents: {'a.xhtml': xhtml(heading)},
            toc: nav(
              navItem('a.xhtml', 'Chapter 1<br/>The Start<a epub:type="noteref" href="#n">1</a>'),
            ),
          ),
        ),
        read(epub(documents: {'a.xhtml': xhtml(heading)})),
      ]) {
        expect(titles(book), ['Chapter 1. The Start']);
        expect(book.chapters.single.paragraphs, [
          ['Chapter 1. The Start'],
          ['Go.'],
        ]);
      }
    });

    test('takes the fuller heading for the title, and says neither twice', () {
      for (final (label, headings, title) in [
        ('Chapter 1', '<h1>Chapter 1: The Start</h1>', 'Chapter 1: The Start'),
        ('The Start', '<h1>Chapter 1</h1><h2>The Start</h2>', 'Chapter 1. The Start'),
        ('Chapter 1: The Start', '<h1>Chapter 1</h1><h2>The Start</h2>', 'Chapter 1: The Start'),
      ]) {
        final book = read(
          epub(
            documents: {'a.xhtml': xhtml('$headings<p>Go.</p>')},
            toc: nav(navItem('a.xhtml', label)),
          ),
        );
        expect(titles(book), [title], reason: headings);
        expect(sentencesOf(book.chapters.single), [title, 'Go.'], reason: headings);
      }
    });

    test('keeps a first paragraph that says what the title says, and other headings', () {
      final book = read(
        epub(
          documents: {'a.xhtml': xhtml('<p>Yes.</p><p>Go.</p>'), 'b.xhtml': page('Part 10', 'On.')},
          toc: nav(navItem('a.xhtml', 'Yes') + navItem('b.xhtml', 'Part 1')),
        ),
      );
      expect(sentencesOf(book.chapters[0]), ['Yes', 'Yes.', 'Go.']);
      expect(sentencesOf(book.chapters[1]), ['Part 1', 'Part 10', 'On.']);
    });

    test('keeps the text of a heading too long to be a title', () {
      final long = 'word ' * 60;
      final book = read(epub(documents: {'a.xhtml': xhtml('<h1>$long</h1><p>Go.</p>')}));
      expect(book.chapters.single.titleSpoken, isFalse);
      expect(sentencesOf(book.chapters.single), [long.trim(), 'Go.']);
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

    test('keeps a page whose self-closed tags HTML would leave open', () {
      for (final head in ['<title/>', '<script src="a.js"/>', '<style />', '<textarea/>']) {
        final body =
            '<!doctype html><html><head>$head</head><body><a id="x"/><p>One<br>two.</p>'
            '<div/><p>Three.</p></body></html>';
        final book = read(epub(documents: {'a.xhtml': body}));
        expect(sentencesOf(book.chapters.single).join(' '), contains('Three.'), reason: head);
        expect(sentencesOf(book.chapters.single).join(' '), startsWith('One'), reason: head);
      }
    });

    test('leaves out a tag that would swallow the page, never closed', () {
      for (final name in [
        'script', 'style', 'title', 'textarea', 'plaintext', 'xmp', 'noembed', 'noframes', //
        'iframe', 'noscript', 'template', 'svg', 'math', 'nav', 'select',
      ]) {
        final body =
            '<body><script>no()</script><p>One.</p><$name><p>Two.</p><div>Three.</div></body>';
        final book = read(epub(documents: {'a.xhtml': body}));
        expect(sentencesOf(book.chapters.single), ['One.', 'Two.', 'Three.'], reason: name);
      }
    });

    test('does not repeat a heading that is only a part of the title', () {
      final book = read(
        epub(
          documents: {'a.xhtml': xhtml('<h1>War and Peace</h1><h2>War</h2><p>Go.</p>')},
          toc: nav(navItem('a.xhtml', 'War and Peace')),
        ),
      );
      expect(sentencesOf(book.chapters.single), ['War and Peace', 'War', 'Go.']);
    });

    test('ends a paragraph of stripped text at its blocks, not at the lines of the source', () {
      final body = '<p>One\nline,\r\nstill one.</p>\n<p>Two.</p><${'a' * 1000}>';
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(book.chapters.single.paragraphs, [
        ['One line, still one.'],
        ['Two.'],
      ]);
    });

    test('takes no tag of a comment or a script for the end of one never closed', () {
      for (final hidden in [
        '<!-- </nav> -->',
        '<script>x = "</nav>";</script>',
        '<style>/* </nav> */</style>',
      ]) {
        final body = '<body><p>One.</p><nav><p>Two.</p>$hidden<p>1 < 2</p></body>';
        final book = read(epub(documents: {'a.xhtml': body}));
        expect(sentencesOf(book.chapters.single), ['One.', 'Two.', '1 < 2'], reason: hidden);
      }
    });

    test('reads on past a comment that is never closed', () {
      const body = '<body><!-- a --><p>One.</p><!-- <p>Two.</p><p>Three.</p></body>';
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(sentencesOf(book.chapters.single), ['One.', 'Two.', 'Three.']);
    });

    test('loses no more than its paragraph to a note mark that is never closed', () {
      const body = '<body><p>One<a epub:type="noteref" href="#n">1</p><p>Two.</p></body>';
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(sentencesOf(book.chapters.single), ['One', 'Two.']);
    });

    test('closes each self-closed tag, so that many of them cost nothing', () {
      final body = '<body>1 < 2${[for (var i = 0; i < 8000; i++) '<p><b id="$i"/>x'].join()}';
      final watch = Stopwatch()..start();
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
      // All of them as written: none left open and reopened, none stripped.
      expect(book.chapters.expand(sentencesOf).skip(1), List.filled(8000, 'x'));
    });

    test('compares the names of well-formed pages in lower case', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml':
                '<HTML><HEAD><TITLE>No</TITLE><SCRIPT>no()</SCRIPT></HEAD>'
                '<BODY><H1 ID="a">Sea</H1><P>Water.</P></BODY></HTML>',
          },
        ),
      );
      expect(titles(book), ['Sea']);
      expect(sentencesOf(book.chapters.single), ['Sea', 'Water.']);
    });

    test('keeps a plain attribute over a prefixed one of the same name', () {
      final book = read(
        epub(
          documents: {
            'a.xhtml': xhtml(
              '<p>Yes<a xmlns:l="u" type="noteref" l:type="simple" href="#n">[1]</a>.</p>',
            ),
          },
        ),
      );
      expect(sentencesOf(book.chapters.single), ['Yes.']);
    });

    test('reads a page HTML would never finish with its tags stripped', () {
      for (final (body, text) in [
        ('<p>1 < 2</p><${'a' * 1000000}>End', ['1 < 2', 'End']),
        ('<p>1 < 2</p><p ${'a' * 1000000}="1">End', ['1 < 2', 'End']),
        ('<p>1 < 2<table>${'x<i></i>' * 30000}', ['1 < 2', 'x' * 30000]),
        (
          '<p>1 &lt; 2</p>${'<div></span>' * 100000}<!-- no --><script>no()</script>End',
          ['1 < 2', 'End'],
        ),
        ('${'<div>' * 100000}x${'</div>' * 100000}', ['x']),
      ]) {
        final book = read(epub(documents: {'a.xhtml': body, 'b.xhtml': xhtml('<p>Next.</p>')}));
        final all = book.chapters.expand(sentencesOf).join(' ');
        expect(all.replaceAll(' ', ''), '${text.join()}Next.'.replaceAll(' ', ''));
      }
    });

    test('strips the tags of formatting left open over many paragraphs', () {
      final body = '<body>${'<p><b><i><u><s><em>x' * 100000}';
      final book = read(epub(documents: {'a.xhtml': body}));
      expect(book.chapters.expand(sentencesOf), List.filled(100000, 'x'));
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
