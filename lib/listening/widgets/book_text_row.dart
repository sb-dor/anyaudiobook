import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/models/book_text_piece.dart';
import 'package:anyaudiobook/listening/widgets/sentence_marks.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext, AppFonts;

/// The sentence of the voice and those with a note.
typedef BookTextMarks = ({int spoken, Set<int> noted});

/// One [piece] of the text. It listens to the marks and is built again only when its own change.
class BookTextRow extends StatefulWidget {
  const BookTextRow({
    required this.piece,
    required this.index,
    required this.direction,
    required this.textSize,
    required this.marked,
    required this.built,
    required this.onTap,
    super.key,
  });

  final BookTextPiece piece;

  /// Its place among the rows.
  final int index;

  final TextDirection direction;
  final double textSize;
  final ValueNotifier<BookTextMarks> marked;

  /// Where the row is found while it is there.
  final Map<int, BookTextRowState> built;

  final ValueChanged<int> onTap;

  @override
  State<BookTextRow> createState() => BookTextRowState();
}

class BookTextRowState extends State<BookTextRow> {
  late BookTextMarks _own;
  List<TapGestureRecognizer> _taps = const <TapGestureRecognizer>[];

  /// Where each sentence starts in the text of the row.
  List<int> _starts = const <int>[];

  RenderSentenceMarks? get _box => switch (context.findRenderObject()) {
    final RenderBox row when row.hasSize => _marksIn(row),
    _ => null,
  };

  static RenderSentenceMarks? _marksIn(RenderObject object) {
    if (object is RenderSentenceMarks) return object;
    RenderSentenceMarks? found;
    object.visitChildren((child) => found ??= _marksIn(child));
    return found;
  }

  TextRange _rangeOf(int sentence) {
    final at = sentence - widget.piece.first;
    final start = _starts[at];
    return TextRange(start: start, end: start + widget.piece.sentences[at].text.length);
  }

  /// Where [sentence] stands, counted from the top of [within]; `null` before the first layout.
  ({double top, double bottom})? placeOf(int sentence, {required RenderObject? within}) {
    final box = _box;
    if (box == null) return null;
    final rect = box.rectOf(_rangeOf(sentence));
    final top = box.localToGlobal(rect.topLeft, ancestor: within).dy;
    return (top: top, bottom: top + rect.height);
  }

  @override
  void initState() {
    super.initState();
    _own = _ownOf(widget.marked.value);
    widget.marked.addListener(_onMarked);
    widget.built[widget.index] = this;
    _readPiece();
  }

  @override
  void didUpdateWidget(BookTextRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.piece, oldWidget.piece)) return;
    _own = _ownOf(widget.marked.value);
    _readPiece();
  }

  @override
  void dispose() {
    widget.marked.removeListener(_onMarked);
    // The same row may have been built elsewhere already.
    if (widget.built[widget.index] == this) widget.built.remove(widget.index);
    _disposeTaps();
    super.dispose();
  }

  void _disposeTaps() {
    for (final tap in _taps) {
      tap.dispose();
    }
  }

  void _readPiece() {
    final piece = widget.piece;
    var start = 0;
    _starts = <int>[
      for (final sentence in piece.sentences)
        (start += sentence.text.length + piece.joint.length) -
            sentence.text.length -
            piece.joint.length,
    ];
    _disposeTaps();
    _taps = <TapGestureRecognizer>[
      for (var at = 0; at < piece.sentences.length; at++)
        TapGestureRecognizer()..onTap = () => widget.onTap(piece.first + at),
    ];
  }

  /// What of [marked] is in this row: -1 when the voice is elsewhere.
  BookTextMarks _ownOf(BookTextMarks marked) {
    final BookTextPiece(:first, :end) = widget.piece;
    bool isOwn(int sentence) => sentence >= first && sentence < end;
    return (
      spoken: isOwn(marked.spoken) ? marked.spoken : -1,
      noted: marked.noted.isEmpty ? const <int>{} : marked.noted.where(isOwn).toSet(),
    );
  }

  void _onMarked() {
    final own = _ownOf(widget.marked.value);
    if (own.spoken == _own.spoken && setEquals(own.noted, _own.noted)) return;
    setState(() => _own = own);
  }

  @override
  Widget build(BuildContext context) {
    final BookTextPiece(:first, :sentences, :joint, :title, :isHeading) = widget.piece;
    final colors = context.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final size = widget.textSize * (isHeading ? 1.45 : 1);
    final text = RichText(
      textScaler: scaler,
      textDirection: widget.direction,
      text: TextSpan(
        style: _styleOf(colors, size: size, scaler: scaler, isHeading: isHeading),
        children: <InlineSpan>[
          if (title != null) TextSpan(text: title),
          for (final (at, sentence) in sentences.indexed)
            TextSpan(
              text: '${sentence.text}$joint',
              // Found by a screen reader when it comes here; that the voice goes on is not told.
              semanticsLabel: first + at == _own.spoken
                  ? Localization.of(context).listeningCurrentSentence(sentence.text)
                  : null,
              recognizer: _taps[at],
              style: switch (first + at) {
                final it when it == _own.spoken => TextStyle(color: colors.spokenInk),
                final it when _own.noted.contains(it) => TextStyle(color: colors.noteInk),
                _ => null,
              },
            ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(
        top: widget.piece.startsChapter ? widget.textSize * 1.6 : 0,
        bottom: switch (widget.piece) {
          BookTextPiece(isHeading: true) => widget.textSize * .9,
          BookTextPiece(endsParagraph: true) => widget.textSize * .85,
          _ => 0,
        },
      ),
      child: Semantics(
        header: isHeading,
        child: SentenceMarks(
          // The letters of Literata from their highest to their lowest, and 3 px around.
          lineHeight: scaler.scale(size) * 1.485 + 6,
          marks: <SentenceMark>[
            for (final sentence in _own.noted)
              if (sentence != _own.spoken) _markOf(sentence, colors.noteBackground),
            if (_own.spoken >= 0) _markOf(_own.spoken, colors.spokenBackground),
          ],
          child: text,
        ),
      ),
    );
  }

  SentenceMark _markOf(int sentence, Color color) {
    final TextRange(:start, :end) = _rangeOf(sentence);
    return (start: start, end: end, color: color);
  }

  static TextStyle _styleOf(
    AppColors colors, {
    required double size,
    required TextScaler scaler,
    required bool isHeading,
  }) => TextStyle(
    fontFamily: AppFonts.reading,
    package: AppFonts.package,
    fontSize: size,
    height: isHeading ? 1.2 : 1.58,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: isHeading ? FontWeight.w600 : FontWeight.w400,
    // The letters are drawn for their size: finer when large.
    fontVariations: <FontVariation>[FontVariation('opsz', scaler.scale(size).clamp(7, 72))],
    color: colors.ink,
  );
}
