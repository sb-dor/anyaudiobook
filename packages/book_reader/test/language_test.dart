import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('speechLanguages', () {
    test('has the 31 languages of the engine, without "na"', () {
      expect(speechLanguages, hasLength(31));
      expect(speechLanguages, containsAll(<String>['en', 'ru', 'uk', 'ja', 'ko', 'id', 'vi']));
      expect(speechLanguages, isNot(contains('na')));
      expect(speechLanguages, isNot(contains('zh')));
    });
  });

  group('detectLanguage', () {
    test('tells Russian, Ukrainian and English apart', () {
      expect(detectLanguage('Она сказала: нет.'), 'ru');
      expect(detectLanguage('Вона сказала: ні, це її книга.'), 'uk');
      expect(detectLanguage('She said no.', declared: 'en-GB'), 'en');
      expect(detectLanguage('Elle a dit non.'), 'na');
      expect(detectLanguage('x', declared: 'tlh'), 'na');
    });

    test('reads the declared language whatever its case, region or length', () {
      expect(detectLanguage('x', declared: 'ENG'), 'en');
      expect(detectLanguage('x', declared: 'rus'), 'ru');
      expect(detectLanguage('x', declared: ' ru '), 'ru');
      expect(detectLanguage('x', declared: 'ru-RU'), 'ru');
      expect(detectLanguage('x', declared: 'pt_BR'), 'pt');
      expect(detectLanguage('x', declared: 'ger'), 'de');
      expect(detectLanguage('x', declared: 'deu'), 'de');
      expect(detectLanguage('x', declared: 'fre'), 'fr');
      expect(detectLanguage('x', declared: 'ukr'), 'uk');
    });

    test('takes the declared language over the look of the text', () {
      expect(detectLanguage('Она сказала: нет.', declared: 'bg'), 'bg');
    });

    test('looks at the text when the declared language is empty or unknown', () {
      expect(detectLanguage('Она сказала: нет.', declared: ''), 'ru');
      expect(detectLanguage('Она сказала: нет.', declared: '  '), 'ru');
      expect(detectLanguage('Она сказала: нет.', declared: 'und'), 'ru');
      expect(detectLanguage('She said no.', declared: '-'), 'na');
    });

    test('is not misled by a stray foreign word', () {
      final russian = '${'Он долго смотрел в окно и молчал весь вечер. ' * 20}Київ.';
      expect(detectLanguage(russian), 'ru');
      expect(detectLanguage('"Да", she said, and left the room without another word.'), 'na');
    });

    test('is "na" without letters', () {
      expect(detectLanguage(''), 'na');
      expect(detectLanguage('1887 — 1914 !'), 'na');
    });
  });
}
