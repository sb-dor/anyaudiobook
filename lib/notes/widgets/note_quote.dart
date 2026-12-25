import 'package:anyaudiobook/listening/widgets/text_direction_of.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts;

/// The words of the sentence a note is about, on the blue of the notes, at most [maxLines] of them.
class NoteQuote extends StatelessWidget {
  const NoteQuote(this.quote, {required this.maxLines, super.key});

  final String quote;

  final int maxLines;

  @override
  Widget build(BuildContext context) => Text(
    quote,
    textDirection: directionOfWords(quote),
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: AppFonts.reading,
      package: AppFonts.package,
      fontSize: 16,
      height: 1.6,
      fontVariations: const <FontVariation>[FontVariation('opsz', 16)],
      color: context.colors.ink,
      backgroundColor: context.colors.noteBackground,
    ),
  );
}
