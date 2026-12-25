import 'package:anyaudiobook/listening/widgets/book_text_row.dart';
import 'package:anyaudiobook/listening/widgets/sentence_marks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The paragraphs of book text that are built, also those a little above and below what is seen.
Iterable<RenderParagraph> _paragraphs(WidgetTester tester) =>
    tester.renderObjectList<RenderParagraph>(
      find.descendant(of: find.byType(BookTextRow), matching: find.byType(RichText)),
    );

/// Where [words] stand on the screen; `null` when the row with them is not built.
Rect? bookTextRect(WidgetTester tester, String words) {
  for (final paragraph in _paragraphs(tester)) {
    final start = paragraph.text.toPlainText(includeSemanticsLabels: false).indexOf(words);
    if (start < 0) continue;
    return paragraph
        .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: start + words.length))
        .map((box) => box.toRect())
        .reduce((all, box) => all.expandToInclude(box))
        .shift(paragraph.localToGlobal(Offset.zero));
  }
  return null;
}

/// The words of the built book text that stand on [color].
List<String> bookTextOn(WidgetTester tester, Color color) => [
  for (final row in tester.widgetList<SentenceMarks>(find.byType(SentenceMarks)))
    for (final mark in row.marks)
      if (mark.color == color)
        (row.child! as RichText).text
            .toPlainText(includeSemanticsLabels: false)
            .substring(mark.start, mark.end),
];

/// Taps the middle of the first line of [words].
Future<void> tapBookText(WidgetTester tester, String words) async {
  final rect = bookTextRect(tester, words)!;
  await tester.tapAt(rect.topLeft + const Offset(12, 12));
  await tester.pump();
}
