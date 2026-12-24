import 'package:anyaudiobook/_core/widget/markup_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// A line of small print whose words between `<link>` tags are underlined. All of it can be
/// tapped: those words alone would be too small to touch.
class LinkLine extends StatelessWidget {
  const LinkLine(this.markup, {required this.onTap, this.textAlign, super.key});

  /// The message, from `Localization`.
  final String markup;

  final VoidCallback onTap;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(
          alignment: textAlign == TextAlign.center
              ? Alignment.center
              : AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: MarkupText(
            markup,
            textAlign: textAlign,
            style: TextStyle(fontSize: 13, height: 1.4, color: context.colors.muted),
            styles: <String, TextStyle>{
              'link': TextStyle(color: context.colors.ink, decoration: TextDecoration.underline),
            },
          ),
        ),
      ),
    ),
  );
}
