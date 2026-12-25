import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:flutter/widgets.dart' show TextDirection;
import 'package:intl/intl.dart' show Bidi;

/// The direction of the text of [book]: that of its language, or of its first words when the language
/// is not known.
TextDirection textDirectionOf(ListeningBook book) {
  if (book.language == 'na') {
    return directionOfWords(book.sentences.take(20).map((sentence) => sentence.text).join(' '));
  }
  return Bidi.isRtlLanguage(book.language) ? TextDirection.rtl : TextDirection.ltr;
}

/// The direction most of the words of [text] have.
TextDirection directionOfWords(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
