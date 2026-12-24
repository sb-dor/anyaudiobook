import 'package:flutter/widgets.dart';

/// Builds the span of one tag from the spans between its opening and closing tag.
typedef MarkupTagBuilder = InlineSpan Function(List<InlineSpan> children);

final RegExp _tagPattern = RegExp(r'<(/?)([a-zA-Z][\w-]*)>');

/// Parses [markup], `Read the <terms>Terms</terms>`, into spans; `null` when the tags do not nest.
///
/// Only the names in [tags] are tags: any other `<name>` stays in the text.
TextSpan? tryParseMarkup(String markup, Map<String, MarkupTagBuilder> tags) {
  final stack = <(String?, List<InlineSpan>)>[(null, <InlineSpan>[])];
  var textStart = 0;
  void addText(int end) {
    if (end > textStart) stack.last.$2.add(TextSpan(text: markup.substring(textStart, end)));
  }

  for (final match in _tagPattern.allMatches(markup)) {
    final name = match.group(2)!;
    final builder = tags[name];
    if (builder == null) continue;
    addText(match.start);
    textStart = match.end;
    if (match.group(1) == '/') {
      if (stack.length == 1 || stack.last.$1 != name) return null;
      final (_, children) = stack.removeLast();
      stack.last.$2.add(builder(children));
    } else {
      stack.add((name, <InlineSpan>[]));
    }
  }
  addText(markup.length);
  return stack.length == 1 ? TextSpan(children: stack.single.$2) : null;
}

/// One localized sentence whose parts are styled by tag name (docs/rules/localization.md, "Styled
/// parts of a sentence"). Markup that does not nest is shown as plain text without its tags.
class MarkupText extends StatelessWidget {
  const MarkupText(this.markup, {required this.styles, this.style, this.textAlign, super.key});

  /// The message, from `Localization`.
  final String markup;

  /// The style of each tag's text, merged into the surrounding style.
  final Map<String, TextStyle> styles;

  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final span = tryParseMarkup(markup, <String, MarkupTagBuilder>{
      for (final MapEntry(key: name, value: style) in styles.entries)
        name: (children) => TextSpan(style: style, children: children),
    });
    return Text.rich(
      span ??
          TextSpan(
            text: markup.replaceAllMapped(
              _tagPattern,
              (match) => styles.containsKey(match.group(2)) ? '' : match.group(0)!,
            ),
          ),
      style: style,
      textAlign: textAlign,
    );
  }
}
