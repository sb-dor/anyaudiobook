import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:flutter/widgets.dart' show TextDirection;
import 'package:intl/intl.dart' show Bidi;

/// The direction of the text of [book]: that of its language, or of its first words when the language
/// is not known.
TextDirection textDirectionOf(ListeningBook book) {
  final rightToLeft = book.language == 'na'
      ? Bidi.detectRtlDirectionality(
          book.sentences.take(20).map((sentence) => sentence.text).join(' '),
        )
      : Bidi.isRtlLanguage(book.language);
  return rightToLeft ? TextDirection.rtl : TextDirection.ltr;
}
