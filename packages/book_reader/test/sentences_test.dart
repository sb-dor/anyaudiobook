import 'dart:math';

import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks that [paragraph] is cut exactly between [sentences].
void expectSentences(String paragraph, List<String> sentences) =>
    expect(splitSentences(paragraph), sentences);

/// Checks that each of [sentences] survives being joined to the others into one paragraph.
void expectJoined(List<String> sentences) => expectSentences(sentences.join(' '), sentences);

final RegExp _letterOrDigit = RegExp(r'[\p{L}\p{N}]', unicode: true);

String _lettersAndDigits(String text) =>
    _letterOrDigit.allMatches(text).map((match) => match[0]).join();

void main() {
  group('splitSentences', () {
    test('keeps abbreviations, initials and numbers whole', () {
      expectSentences('Mr. Holmes sat. "Why?" he asked. I left.', [
        'Mr. Holmes sat.',
        '"Why?" he asked.',
        'I left.',
      ]);
      expectSentences('Он ушёл, т. е. сбежал. «Куда?» — спросил я.', [
        'Он ушёл, т. е. сбежал.',
        '«Куда?» — спросил я.',
      ]);
      expectSentences('It cost 3.50 in 1887. J. H. Watson paid…', [
        'It cost 3.50 in 1887.',
        'J. H. Watson paid…',
      ]);
      expect(splitSentences('  \n '), isEmpty);
    });

    test('cuts a text without full stops to the limit', () {
      final words = List.filled(400, 'слово');
      final long = splitSentences(words.join(' '));
      expect(long.every((s) => s.length <= 300), isTrue);
      expect(long.join(' '), words.join(' '));
      expect(splitSentences('a' * 1000).map((s) => s.length), [300, 300, 300, 100]);
    });

    test('keeps Russian dialogue with dashes apart', () {
      expectSentences('— Да, — сказал он. — Пойдём.', ['— Да, — сказал он.', '— Пойдём.']);
      expectSentences('«— Да, — сказал он. — Пойдём.»', ['«— Да, — сказал он.', '— Пойдём.»']);
      expectSentences('— Кто здесь? — крикнула она. — Это я! — ответил голос.', [
        '— Кто здесь? — крикнула она.',
        '— Это я! — ответил голос.',
      ]);
      expectSentences('— Кто? — Я. — Ну заходи.', ['— Кто?', '— Я.', '— Ну заходи.']);
      expectSentences('— Нет. — Он встал.— Никогда.', ['— Нет.', '— Он встал.', '— Никогда.']);
    });

    test('keeps English dialogue with its speaker', () {
      expectSentences('“Go!” she cried. “Now.” He went.', [
        '“Go!” she cried.',
        '“Now.”',
        'He went.',
      ]);
      expectSentences('‘No.’ Then silence.', ['‘No.’', 'Then silence.']);
      expectSentences("'Stop,' he said. 'Why?'", ["'Stop,' he said.", "'Why?'"]);
    });

    test('keeps ellipses and repeated marks together', () {
      expectJoined(['Неужели?!', 'Не может быть!..', 'А что, если…', 'Да...', 'Нет?..']);
      expectJoined(['Really?!', 'Wait...', 'What‽', 'No!!!']);
      expectSentences('Он… не знаю… ушёл.', ['Он… не знаю… ушёл.']);
      expectSentences('...And then it rained.', ['...And then it rained.']);
      expectSentences('Wait . . . Then go.', ['Wait . . .', 'Then go.']);
    });

    test('keeps quotes and brackets that follow the stop', () {
      expectJoined(['He ran (or so he said.)', 'She did not.', 'It was "the end."', 'Done.']);
      expectJoined(['Он сказал: «Хватит».', 'Потом (подумав!) ушёл.']);
      expectSentences('Il a dit : « Non. » Puis il partit.', [
        'Il a dit : « Non. »',
        'Puis il partit.',
      ]);
      expectSentences('Er rief: »Nein.« Dann ging er.', ['Er rief: »Nein.«', 'Dann ging er.']);
      expectSentences('Er rief: „Nein.“ Dann ging er.', ['Er rief: „Nein.“', 'Dann ging er.']);
      expectSentences('So it was.[12] Nobody came.', ['So it was.[12]', 'Nobody came.']);
    });

    test('does not stop at common English abbreviations', () {
      expectJoined(['Dr. Watson and Mrs. Hudson met Prof. Moriarty.', 'They left.']);
      expectJoined(['We walked to St. Paul’s on Fleet St. that day.', 'Ms. Adler waved.']);
      expectJoined(['Bring tools, e.g. The big saw, i.e. Tom’s, vs. Ann’s.', 'Go.']);
      expectJoined(['No. 10 is on p. 5 of vol. 2, ch. 3.', 'No.', 'I will not.']);
      expectJoined(['Born Jan. 5, 1900, he lived approx. 80 years.', 'He died.']);
      expectJoined(['We sold nails, screws, etc.', 'The shop closed at 5 p.m. on Friday.']);
      expectJoined(['Messrs. Holmes and Watson met Mme. Dupin and Mlle. Roget.', 'So.']);
      expectJoined(['So do I.', 'Then we left.', 'It was not you but I.', 'We knew.']);
      expectJoined(['The U.S. Army and J.H. Watson arrived.', 'Good.']);
    });

    test('does not stop at common Russian abbreviations', () {
      expectJoined(['Он живёт на ул. Ленина, д. 5, кв. 7.', 'Это рядом.']);
      expectJoined(['Мы купили хлеб, соль и т. д.', 'Потом ушли.']);
      expectJoined(['Были там волки, лисы и т. п.', 'Никто не вышел.']);
      expectJoined(['Пришли Иванов, Петров и др.', 'Все сели.']);
      expectJoined(['Это было в 1887 г.', 'Он уехал в г. Москву на р. Волге.']);
      expectJoined(['Билет стоит 1 500 р. 50 коп. с человека.', 'Дорого.']);
      expectJoined(['Шли 1941–1945 гг.', 'Война кончилась.']);
      expectJoined(['См. стр. 5 и рис. 2, а также проф. Павлова.', 'Всё.']);
      expectJoined(['Собор св. Петра, т.е. Главный.', 'Да.']);
    });

    test('does not stop inside a spaced "т. е.", "т. к.", "т. н." or "т. о."', () {
      expectJoined(['Пришёл старший, т. е. Иван.', 'Все встали.']);
      expectJoined(['Он остался, т. к. Москва горела.', 'Это т. н. Хозяин.', 'Т. о. Победа.']);
      for (final space in ['\u00A0', '\u2009', '\u202F']) {
        expectSentences('Старший, т.$spaceе.$spaceИван.', ['Старший, т. е. Иван.']);
      }
    });

    test('does not stop before a hyphen written onto the stop', () {
      expectSentences('— Да. - Нет.', ['— Да.', '- Нет.']);
      expectSentences('The U.S.-Soviet talks failed.', ['The U.S.-Soviet talks failed.']);
      expectSentences('The U.S.\u2011Soviet talks.', ['The U.S.\u2011Soviet talks.']);
      expectSentences('Он читал Ж.-Ж. Руссо и J.-P. Sartre.', [
        'Он читал Ж.-Ж. Руссо и J.-P. Sartre.',
      ]);
      expectSentences('Это конец.-Нет.', ['Это конец.-Нет.']);
      for (final dash in ['—', '–', '―']) {
        expectSentences('Нет.$dash Никогда.', ['Нет.', '$dash Никогда.']);
      }
    });

    test('ends a sentence at an abbreviation that is also a common word', () {
      expectJoined(['Скажи это им.', 'Они поймут.']);
      expectJoined(['Они остановились у гор.', 'Мы пошли дальше.']);
      expectJoined(['В нём метр восемьдесят см.', 'Он высок.']);
      expectJoined(['Доска длиной 80 см.', 'Она тяжёлая.']);
      expectJoined(['Не хватило двадцати пяти см.', 'Жаль.']);
      expectJoined(['Подробнее см. Павлова, а также (см. Приложение).', 'Всё.']);
      expectJoined(['См. Толкового словаря том второй.', 'Всё.']);
    });

    test('does not stop after "Jr.", "Sr." and, after a name, "мл." and "ст."', () {
      expectJoined(['We met Sammy Davis Jr. Band members and John Smith Sr. Then we left.']);
      expectJoined(['Пришли Иванов мл. Пётр и Петров ст. Павел.', 'Все сели.']);
      expectJoined(['Налил пятьдесят мл.', 'Выпил.']);
      expectJoined(['Налил 50 мл.', 'Выпил.']);
    });

    test('takes a stress mark as a part of its word', () {
      expectJoined(['Выпал сне\u0301г.', 'Все ушли.']);
    });

    test('keeps initials with their surname', () {
      expectJoined(['Это написал А. С. Пушкин.', 'Мы читали.']);
      expectJoined(['Пушкин А. С. родился в Москве.', 'Так.']);
      expectJoined(['Спросите у Л. Н. Толстого.', 'G. K. Chesterton agreed.']);
    });

    test('keeps times, dates, prices and web addresses whole', () {
      expectJoined([
        r'At 10:30 on 24.12.2026 it cost $1,299.99, or 3,5 € more.',
        'See www.example.com/a.b?c=1 or write to j.doe@mail.org today.',
        'Pi is 3.14.',
        'Version 2.0.1 is out!',
      ]);
    });

    test('keeps the numbers of a list with their items', () {
      expectSentences('1. Apples. 2. Pears. 3. Plums.', ['1. Apples.', '2. Pears.', '3. Plums.']);
      expectSentences('Купить: 1. Хлеб.', ['Купить: 1. Хлеб.']);
    });

    test('ends at CJK, Arabic and Hindi stops', () {
      expectSentences('他走了。她笑了！真的？好……“是的。”完了', ['他走了。', '她笑了！', '真的？', '好……', '“是的。”', '完了']);
      expectSentences('「はい。」そして。', ['「はい。」', 'そして。']);
      expectSentences('هل أنت هنا؟ نعم.', ['هل أنت هنا؟', 'نعم.']);
      expectSentences('वह गया। वह आया॥', ['वह गया।', 'वह आया॥']);
    });

    test('makes all spaces plain and drops soft hyphens', () {
      expectSentences('Mr.\u00A0Holmes\u2009sat\ndown.\u202FHe\u00ADro \t left.\uFEFF', [
        'Mr. Holmes sat down.',
        'Hero left.',
      ]);
    });

    test('never returns punctuation alone', () {
      expect(splitSentences('...'), isEmpty);
      expect(splitSentences('* * *'), isEmpty);
      expect(splitSentences('— …!? «»'), isEmpty);
      expect(splitSentences('-' * 1000), isEmpty);
      expectSentences('Yes. ... No.', ['Yes. ...', 'No.']);
      expectSentences('* * * The end.', ['* * * The end.']);
      expectSentences('Hi. 😊', ['Hi. 😊']);
      expectSentences('好。……。', ['好。……。']);
      expectSentences('${'a' * 299}. ***', ['${'a' * 299}.']);
    });

    test('cuts a long sentence at the last comma, semicolon, colon or dash', () {
      for (final mark in [',', ';', ':', ' —', ' –', ' -', '—']) {
        expect(splitSentences('one two$mark three four five', limit: 16), [
          'one two$mark',
          'three four five',
        ], reason: mark);
      }
      expect(splitSentences('a, b, c d e f g h', limit: 10), ['a, b,', 'c d e f g', 'h']);
      expect(splitSentences('他走了，她笑了，好', limit: 5), ['他走了，', '她笑了，好']);
    });

    test('does not cut inside a number or a hyphenated word', () {
      expect(splitSentences('it was 1,000,000 strong', limit: 12), [
        'it was',
        '1,000,000',
        'strong',
      ]);
      expect(splitSentences('a well-known fact', limit: 10), ['a', 'well-known', 'fact']);
    });

    test('never splits a surrogate pair or a joined emoji', () {
      const family = '👨‍👩‍👧‍👦';
      expect(splitSentences('ab😀cd', limit: 3), ['ab', '😀c', 'd']);
      expect(splitSentences('a$family${family}b', limit: 12), ['a$family', '${family}b']);
      expect(splitSentences('abce\u0301', limit: 4), ['abc', 'e\u0301']);
      // A single character longer than the limit is cut between code points, never inside one.
      final pieces = splitSentences('a$family', limit: 4);
      expect(pieces.first, startsWith('a'));
      for (final piece in pieces) {
        expect(piece.length, lessThanOrEqualTo(4));
        expect(piece.runes.where((rune) => rune >= 0xD800 && rune <= 0xDFFF), isEmpty);
      }
    });

    test('keeps the letters, their order, the limit and the trimming of random prose', () {
      const parts = [
        'Mr.', 'он', 'Да', 'т.', 'е.', 'г.', '1887', '3.50', 'J.', 'etc.', '—', '«', '»', '"', //
        '(', ')', '.', '!', '?', '…', '...', ',', ';', ':', '。', '，', '😀', '👨‍👩‍👧‍👦', 'é', //
        '\u00A0', '\u00AD', '\n', 'слово', 'word', 'a', 'supercalifragilisticexpialidocious',
      ];
      final random = Random(1);
      for (var run = 0; run < 2000; run++) {
        final text = List.generate(
          random.nextInt(60),
          (_) => '${parts[random.nextInt(parts.length)]}${random.nextBool() ? ' ' : ''}',
        ).join();
        final limit = 20 + random.nextInt(60);
        final sentences = splitSentences(text, limit: limit);
        expect(_lettersAndDigits(sentences.join()), _lettersAndDigits(text), reason: text);
        for (final sentence in sentences) {
          expect(sentence, isNotEmpty, reason: text);
          expect(sentence, sentence.trim(), reason: text);
          expect(sentence.length, lessThanOrEqualTo(limit), reason: text);
          expect(sentence, contains(_letterOrDigit), reason: text);
        }
      }
    });

    test('takes linear time', () {
      // Generous: a quadratic cut takes minutes here, a linear one a fraction of a second each.
      <String>[
        'слово ' * 170000,
        'a' * 1000000,
        '🇺' * 500000,
        '.' * 1000000,
        '. ' * 500000,
        'a. — ' * 200000,
        '"' * 1000000,
      ].forEach(splitSentences);
    }, timeout: const Timeout(Duration(seconds: 30)));
  });

  group('shortBeginning', () {
    test('leaves a sentence of up to 80 characters whole', () {
      expect(shortBeginning('I left.'), ('I left.', null));
      final eighty = '${'a' * 39}, ${'b' * 39}';
      expect(shortBeginning(eighty), (eighty, null));
    });

    test('cuts at the first punctuation between 30 and 80 characters', () {
      expect(
        shortBeginning(
          'When the long day was over at last, he sat down by the fire and read until midnight had passed.',
        ),
        (
          'When the long day was over at last,',
          'he sat down by the fire and read until midnight had passed.',
        ),
      );
      for (final mark in [',', ';', ':', ' —']) {
        final sentence = 'Yes, after all of that long waiting$mark he, too, ${'went ' * 12}away.';
        final (beginning, rest) = shortBeginning(sentence);
        expect(beginning, 'Yes, after all of that long waiting$mark');
        expect('$beginning $rest', sentence);
      }
    });

    test('cuts at the last space before 80 without such punctuation', () {
      final sentence = 'word ' * 30 + 'end.';
      final (beginning, rest) = shortBeginning(sentence);
      expect(beginning.length, 79);
      expect('$beginning $rest', sentence);
    });

    test('leaves a sentence without a place to cut whole', () {
      expect(shortBeginning('a' * 120), ('a' * 120, null));
      expect(shortBeginning('好' * 120), ('好' * 120, null));
    });
  });
}
