import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// How high the ink of [char] is in 1-point Times, from the metrics of the font.
double _ink(String char) {
  if ('.,'.contains(char)) return 0.11;
  if ('—–-'.contains(char)) return 0.05;
  if ('gy'.contains(char)) return 0.68;
  if ('pqру'.contains(char)) return 0.665;
  if ('acemnorsuvwxzавгежзиклмнопстхчшъыьэюя'.contains(char)) return 0.458;
  if (char == 't') return 0.57;
  if ('фj'.contains(char)) return 0.9;
  if ('дцщ'.contains(char)) return 0.6;
  return 0.672;
}

double? _sizeOf(String text, {double size = 11, Map<int, double> raised = const {}}) => typeSize([
  for (final (index, rune) in text.runes.indexed)
    if (rune != 0x20) (rune, _ink(String.fromCharCode(rune)) * (raised[index] ?? size)),
]);

void main() {
  for (final (name, text) in const [
    ('Latin with low letters', 'the young man stopped quickly'),
    ('Latin without them', 'a man came to see us at home'),
    ('Latin of low letters only', 'our own cares were numerous'),
    ('a title', 'The Storm 2'),
    ('capitals', 'CHAPTER ONE'),
    ('digits with words', '12 June 1914'),
    ('Cyrillic with low letters', 'по утрам дул сырой ветер'),
    ('Cyrillic without them', 'никто из них не знал об этом'),
    ('a Cyrillic title', 'Весна 3'),
    ('Cyrillic capitals', 'ГЛАВА ПЕРВАЯ'),
  ]) {
    test('is that of the type for $name', () {
      expect(_sizeOf(text), closeTo(11, 0.4));
    });
  }

  test('takes no heed of a raised mark', () {
    expect(_sizeOf('a ferry1 was there', size: 9, raised: {7: 5.5}), closeTo(9, 0.3));
  });

  test('takes no heed of one large capital', () {
    expect(_sizeOf('The morning came', raised: {0: 30}), closeTo(11, 0.4));
  });

  test('is that of the tallest digit where there are no letters', () {
    expect(_sizeOf('12', size: 24), closeTo(24, 0.8));
    expect(_sizeOf('— 4 —'), closeTo(11, 0.4));
    // Old-style digits: "1" is as low as "x", "4" hangs down.
    expect(typeSize([(0x31, 4.8), (0x34, 7.2)]), closeTo(10.7, 0.1));
  });

  test('takes no heed of a digit beside letters', () {
    expect(_sizeOf('1 а', size: 9, raised: {0: 5.5}), closeTo(9, 0.3));
  });

  test('is unknown for a line without letters and digits', () {
    expect(_sizeOf('* * *'), isNull);
    expect(_sizeOf('—'), isNull);
  });
}
