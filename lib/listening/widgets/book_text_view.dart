import 'dart:async';
import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/models/book_text_piece.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/sentence_marks.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext, AppFonts, UiButton;

/// Lines longer than this are hard to read: a wider window gets wider margins.
const double _maxTextWidth = 600;

/// Where the text fades out at the top and at the bottom.
const double _topFade = 18;
const double _bottomFade = 26;

const Duration _followTime = Duration(milliseconds: 300);

/// The text of [book] with the sentence of the voice marked and kept in the upper third, until the
/// listener scrolls away; a button then leads back to the voice.
///
/// It fills the room it gets. Only the paragraphs in sight are laid out, and of a book of any length
/// only the one that holds the new sentence is built again.
class BookTextView extends StatefulWidget {
  const BookTextView({
    required this.book,
    required this.sentence,
    required this.noted,
    required this.onSentenceTap,
    required this.textSize,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 40),
    super.key,
  });

  final ListeningBook book;

  /// The sentence the voice is at.
  final int sentence;

  /// The sentences with a note.
  final Set<int> noted;

  final ValueChanged<int> onSentenceTap;

  /// One of `AppSettings.readingSizes`.
  final double textSize;

  /// Around the text. The sides grow with the window, see [_maxTextWidth].
  final EdgeInsets padding;

  @override
  State<BookTextView> createState() => _BookTextViewState();
}

class _BookTextViewState extends State<BookTextView> {
  final ScrollController _scroll = ScrollController(keepScrollOffset: false);
  late final ValueNotifier<_Marked> _marked = ValueNotifier<_Marked>((
    spoken: widget.sentence,
    noted: widget.noted,
  ));

  /// Whether the view goes with the voice.
  final ValueNotifier<bool> _follows = ValueNotifier<bool>(true);

  /// The rows on screen and a little beyond, by their place in [_rows].
  final Map<int, _BookTextRowState> _built = <int, _BookTextRowState>{};

  late List<BookTextPiece> _rows;
  late TextDirection _direction;

  /// The row the scroll offsets are counted from: any row can be shown without laying out those
  /// before it, as they grow upwards from here.
  late int _anchor;

  /// What stood at the top when the listener stopped scrolling, and how far below the top.
  (int, double) _looked = (0, 0);

  BoxConstraints? _laidOut;
  bool _arranging = false;

  @override
  void initState() {
    super.initState();
    _readBook();
    _anchor = _rowOf(widget.sentence);
    _arrange();
  }

  @override
  void didUpdateWidget(BookTextView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.book.sentences, oldWidget.book.sentences)) {
      _readBook();
      _follows.value = true;
      _anchor = _rowOf(widget.sentence);
      _arrange();
    } else if (widget.book.language != oldWidget.book.language) {
      _direction = _directionOf(widget.book);
      _arrange();
    }
    if (widget.textSize != oldWidget.textSize || widget.padding != oldWidget.padding) _arrange();
    _marked.value = (spoken: widget.sentence, noted: widget.noted);
    if (widget.sentence != oldWidget.sentence && _follows.value) {
      _afterLayout(() => _show(widget.sentence));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.textScalerOf(context);
    _arrange();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _marked.dispose();
    _follows.dispose();
    super.dispose();
  }

  void _readBook() {
    _rows = BookTextPiece.of(widget.book);
    _direction = _directionOf(widget.book);
  }

  static TextDirection _directionOf(ListeningBook book) {
    final rightToLeft = book.language == 'na'
        ? Bidi.detectRtlDirectionality(
            book.sentences.take(20).map((sentence) => sentence.text).join(' '),
          )
        : Bidi.isRtlLanguage(book.language);
    return rightToLeft ? TextDirection.rtl : TextDirection.ltr;
  }

  /// The row that holds [sentence].
  int _rowOf(int sentence) {
    // A title alone starts where the row after it does: the last one that fits holds the sentence.
    var (low, high) = (0, _rows.length - 1);
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      if (_rows[middle].first <= sentence) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }
    return low;
  }

  void _afterLayout(VoidCallback action) => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) action();
    })
    ..ensureVisualUpdate();

  /// Once the text has its new shape, brings back what the listener was at.
  void _arrange() {
    if (_arranging) return;
    _arranging = true;
    _afterLayout(() {
      _arranging = false;
      if (_follows.value) {
        _show(widget.sentence, atOnce: true);
      } else {
        final (sentence, below) = _looked;
        _place(sentence, below, atOnce: true);
      }
    });
  }

  /// Where [sentence] stands, counted from the top of the view; `null` when its row is not laid out.
  ({double top, double bottom})? _find(int sentence) {
    final row = _built[_rowOf(sentence)];
    final box = row?._box;
    if (row == null || box == null) return null;
    final rect = box.rectOf(row._rangeOf(sentence));
    final top = box.localToGlobal(rect.topLeft, ancestor: context.findRenderObject()).dy;
    return (top: top, bottom: top + rect.height);
  }

  /// Brings [sentence] into the upper third, if it is not there in full already.
  void _show(int sentence, {bool atOnce = false}) {
    final height = _scroll.position.viewportDimension;
    final place = _find(sentence);
    final low = height - _bottomFade;
    if (!atOnce && place != null) {
      if (place.top >= _topFade && place.top <= height / 3 && place.bottom <= low) return;
    }
    final long = place != null && place.bottom - place.top > low - height * .2;
    _place(sentence, long ? _topFade : math.max(_topFade, height * .2), atOnce: atOnce);
  }

  /// Scrolls until [sentence] stands [below] the top of the view.
  void _place(int sentence, double below, {bool atOnce = false}) {
    final place = _find(sentence);
    final position = _scroll.position;
    if (place == null) {
      // Too far to scroll there: the text is laid out anew around it.
      final row = _rowOf(sentence);
      if (row == _anchor) {
        position.jumpTo(math.max(-below, position.minScrollExtent));
      } else {
        // The offsets change their meaning with the anchor, in the same frame.
        position
          ..jumpTo(position.pixels)
          ..correctPixels(-below);
        setState(() => _anchor = row);
      }
      _afterLayout(() {
        // Not a second time: a row that is not there now will not be.
        if (_find(sentence) != null) _place(sentence, below, atOnce: true);
      });
      return;
    }
    final target = math.max(position.pixels + place.top - below, position.minScrollExtent);
    if (atOnce || MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(target);
    } else {
      unawaited(position.animateTo(target, duration: _followTime, curve: Curves.easeOutCubic));
    }
  }

  void _backToVoice() {
    _follows.value = true;
    _show(widget.sentence);
  }

  void _onTap(int sentence) {
    // The voice comes to where the listener is.
    _follows.value = true;
    widget.onSentenceTap(sentence);
    if (sentence == widget.sentence) _show(sentence);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    // The view itself moves without a finger and without a direction.
    final byHand = switch (notification) {
      UserScrollNotification(:final direction) => direction != ScrollDirection.idle,
      ScrollUpdateNotification(:final dragDetails) => dragDetails != null,
      _ => false,
    };
    if (byHand) _follows.value = false;
    if (notification is ScrollEndNotification && !_follows.value) _afterLayout(_look);
    return false;
  }

  /// Remembers what is at the top.
  void _look() {
    final rows = _built.keys.toList()..sort();
    for (final index in rows) {
      final row = _rows[index];
      for (var sentence = row.first; sentence < row.end; sentence++) {
        final place = _find(sentence);
        if (place == null || place.top < _topFade) continue;
        _looked = (sentence, place.top);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: <Widget>[
      Positioned.fill(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (_laidOut != constraints) {
              _laidOut = constraints;
              _arrange();
            }
            return NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: _BookScroll(
                controller: _scroll,
                rows: _rows,
                anchor: _anchor,
                direction: _direction,
                textSize: widget.textSize,
                padding: _paddingIn(constraints),
                marked: _marked,
                built: _built,
                onTap: _onTap,
              ),
            );
          },
        ),
      ),
      const Positioned(top: 0, left: 0, right: 0, child: _Fade(height: _topFade, top: true)),
      const Positioned(bottom: 0, left: 0, right: 0, child: _Fade(height: _bottomFade, top: false)),
      Positioned(
        left: 16,
        right: 16,
        bottom: 12,
        child: _BackToVoice(follows: _follows, onPressed: _backToVoice),
      ),
    ],
  );

  /// Under the text there is room for the last sentence to come as high as any other.
  EdgeInsets _paddingIn(BoxConstraints constraints) {
    final EdgeInsets(:left, :right, :top, :bottom) = widget.padding;
    final spare = math.max<double>(0, (constraints.maxWidth - left - right - _maxTextWidth) / 2);
    return EdgeInsets.fromLTRB(
      left + spare,
      top,
      right + spare,
      math.max(bottom, constraints.maxHeight * 2 / 3),
    );
  }
}

/// The sentence of the voice and those with a note.
typedef _Marked = ({int spoken, Set<int> noted});

/// The rows, those before the anchor upwards from it.
class _BookScroll extends StatelessWidget {
  const _BookScroll({
    required this.controller,
    required this.rows,
    required this.anchor,
    required this.direction,
    required this.textSize,
    required this.padding,
    required this.marked,
    required this.built,
    required this.onTap,
  });

  final ScrollController controller;
  final List<BookTextPiece> rows;
  final int anchor;
  final TextDirection direction;
  final double textSize;
  final EdgeInsets padding;
  final ValueNotifier<_Marked> marked;
  final Map<int, _BookTextRowState> built;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const center = ValueKey<String>('from the anchor');
    final sides = EdgeInsets.only(left: padding.left, right: padding.right);
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: CustomScrollView(
        controller: controller,
        center: center,
        semanticChildCount: rows.length,
        slivers: <Widget>[
          SliverPadding(
            padding: sides.copyWith(top: padding.top),
            sliver: SliverList(
              delegate: _RowsDelegate(this, count: anchor, indexOf: (at) => anchor - 1 - at),
            ),
          ),
          SliverPadding(
            key: center,
            padding: sides.copyWith(bottom: padding.bottom),
            sliver: SliverList(
              delegate: _RowsDelegate(
                this,
                count: rows.length - anchor,
                indexOf: (at) => anchor + at,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Builds the rows again only when the text or its look has changed: a new sentence of the voice is
/// the business of the rows themselves.
class _RowsDelegate extends SliverChildBuilderDelegate {
  _RowsDelegate(this._scroll, {required int count, required int Function(int at) indexOf})
    : super(
        (context, at) {
          final index = indexOf(at);
          return BookTextRow(
            key: ValueKey<int>(index),
            piece: _scroll.rows[index],
            index: index,
            direction: _scroll.direction,
            textSize: _scroll.textSize,
            marked: _scroll.marked,
            built: _scroll.built,
            onTap: _scroll.onTap,
          );
        },
        childCount: count,
        addAutomaticKeepAlives: false,
        semanticIndexCallback: (_, at) => indexOf(at),
      );

  final _BookScroll _scroll;

  @override
  bool shouldRebuild(_RowsDelegate oldDelegate) =>
      !identical(_scroll.rows, oldDelegate._scroll.rows) ||
      _scroll.anchor != oldDelegate._scroll.anchor ||
      _scroll.direction != oldDelegate._scroll.direction ||
      _scroll.textSize != oldDelegate._scroll.textSize;
}

/// One [piece] of the text. It listens to the marks and is built again only when its own change.
class BookTextRow extends StatefulWidget {
  const BookTextRow({
    required this.piece,
    required this.index,
    required this.direction,
    required this.textSize,
    required this._marked,
    required this._built,
    required this.onTap,
    super.key,
  });

  final BookTextPiece piece;

  /// Its place among the rows.
  final int index;

  final TextDirection direction;
  final double textSize;
  final ValueNotifier<_Marked> _marked;

  /// Where the row is found while it is there.
  final Map<int, _BookTextRowState> _built;

  final ValueChanged<int> onTap;

  @override
  State<BookTextRow> createState() => _BookTextRowState();
}

class _BookTextRowState extends State<BookTextRow> {
  late _Marked _own;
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

  @override
  void initState() {
    super.initState();
    _own = _ownOf(widget._marked.value);
    widget._marked.addListener(_onMarked);
    widget._built[widget.index] = this;
    _readPiece();
  }

  @override
  void didUpdateWidget(BookTextRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.piece, oldWidget.piece)) return;
    _own = _ownOf(widget._marked.value);
    _readPiece();
  }

  @override
  void dispose() {
    widget._marked.removeListener(_onMarked);
    // The same row may have been built elsewhere already.
    if (widget._built[widget.index] == this) widget._built.remove(widget.index);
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
  _Marked _ownOf(_Marked marked) {
    final BookTextPiece(:first, :end) = widget.piece;
    bool isOwn(int sentence) => sentence >= first && sentence < end;
    return (
      spoken: isOwn(marked.spoken) ? marked.spoken : -1,
      noted: marked.noted.isEmpty ? const <int>{} : marked.noted.where(isOwn).toSet(),
    );
  }

  void _onMarked() {
    final own = _ownOf(widget._marked.value);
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

/// Hides the end of the text under the colour of the page.
class _Fade extends StatelessWidget {
  const _Fade({required this.height, required this.top});

  final double height;
  final bool top;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.background;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: top ? Alignment.topCenter : Alignment.bottomCenter,
              end: top ? Alignment.bottomCenter : Alignment.topCenter,
              colors: <Color>[color, color.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackToVoice extends StatelessWidget {
  const _BackToVoice({required this.follows, required this.onPressed});

  final ValueNotifier<bool> follows;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: follows,
    builder: (context, _) => follows.value
        ? const SizedBox.shrink()
        : Center(
            child: UiButton.secondary(
              label: Localization.of(context).listeningBackToVoice,
              filled: true,
              onPressed: onPressed,
            ),
          ),
  );
}
