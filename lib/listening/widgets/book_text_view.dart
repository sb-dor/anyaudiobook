import 'dart:async';
import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/models/book_text_piece.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_row.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Lines longer than this are hard to read: a wider window gets wider margins.
const double _maxTextWidth = 600;

/// Where the text fades out at the top and at the bottom.
const double _topFade = 18;
const double _bottomFade = 26;

const Duration _followTime = Duration(milliseconds: 300);

/// Starts the voice somewhere else in the text from outside of it, as a tap on a sentence does.
class BookTextController {
  _BookTextViewState? _view;

  /// Lets the voice begin at [sentence], and the text go there also when the listener has scrolled
  /// away. Does nothing while no text is on show.
  void goTo(int sentence) => _view?._onTap(sentence);
}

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
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(24, 20, 24, 40),
    super.key,
  });

  final BookTextController? controller;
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
  late final _BookScrollController _scroll = _BookScrollController(
    onMoved: _leave,
    onReleased: _showAfterLayout,
  );
  late final ValueNotifier<BookTextMarks> _marked = ValueNotifier<BookTextMarks>((
    spoken: widget.sentence,
    noted: widget.noted,
  ));

  /// Whether the view goes with the voice.
  final ValueNotifier<bool> _follows = ValueNotifier<bool>(true);

  /// The rows on screen and a little beyond, by their place in [_rows].
  final Map<int, BookTextRowState> _built = <int, BookTextRowState>{};

  late List<BookTextPiece> _rows;
  late TextDirection _direction;

  /// The row the scroll offsets are counted from: any row can be shown without laying out those
  /// before it, as they grow upwards from here.
  late int _anchor;

  /// Where the listener is while the view does not go with the voice: this part of the sentence
  /// stands so far below the top. It is as new as the last frame, also while the text is moving.
  ({int sentence, double part, double below}) _looked = (sentence: 0, part: 0, below: 0);

  BoxConstraints? _laidOut;

  /// What is to be done once the next frame is laid out, all at once: see [_settle].
  bool _settles = false;
  bool _arranges = false;
  bool _shows = false;
  bool _looks = false;

  /// The second step of a move that was too far for one.
  VoidCallback? _arrives;

  @override
  void initState() {
    super.initState();
    widget.controller?._view = this;
    _readBook();
    _anchor = _rowOf(widget.sentence);
    _arrange();
  }

  @override
  void didUpdateWidget(BookTextView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?._view = null;
      widget.controller?._view = this;
    }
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
      _showAfterLayout();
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
    // Another text may have taken its place already.
    if (widget.controller?._view == this) widget.controller?._view = null;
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

  void _settleAfterLayout() {
    if (_settles) return;
    _settles = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _settles = false;
        if (mounted && _scroll.hasClients) _settle();
      })
      ..ensureVisualUpdate();
  }

  /// Moves the text at most once after a frame: a second move would measure the layout from before
  /// the first. What is left out is part of what is done.
  void _settle() {
    final (arranges, shows, looks, arrives) = (_arranges, _shows, _looks, _arrives);
    _arranges = _shows = _looks = false;
    _arrives = null;
    if (arranges) {
      _bringBack();
    } else if (shows && _follows.value) {
      _show(widget.sentence);
    } else if (arrives != null) {
      arrives();
    } else if (looks && !_follows.value) {
      _look();
    }
  }

  /// To be called when the text gets a new shape.
  void _arrange() {
    _arranges = true;
    _settleAfterLayout();
  }

  /// To be called when the voice is elsewhere, or the text did not get to it.
  void _showAfterLayout() {
    _shows = true;
    _settleAfterLayout();
  }

  /// Brings back what the listener was at, in the new shape of the text.
  void _bringBack() {
    if (_follows.value) {
      _show(widget.sentence, atOnce: true);
    } else {
      final (:sentence, :part, :below) = _looked;
      final third = _scroll.position.viewportDimension / 3;
      _place(sentence, math.min(below, third), part: part, atOnce: true);
    }
  }

  /// Where [sentence] stands, counted from the top of the view; `null` when its row is not laid out.
  ({double top, double bottom})? _find(int sentence) =>
      _built[_rowOf(sentence)]?.placeOf(sentence, within: context.findRenderObject());

  /// Brings [sentence] into the upper third, if it does not stand there in full already.
  void _show(int sentence, {bool atOnce = false}) {
    final height = _scroll.position.viewportDimension;
    final place = _find(sentence);
    final low = height - _bottomFade;
    // What is on its way does not stand there.
    if (!atOnce && place != null && !_scroll.position.isScrollingNotifier.value) {
      if (place.top >= _topFade && place.top <= height / 3 && place.bottom <= low) return;
    }
    final long = place != null && place.bottom - place.top > low - height * .2;
    _place(sentence, long ? _topFade : math.max(_topFade, height * .2), atOnce: atOnce);
  }

  /// Scrolls until [sentence], or what comes after this [part] of it, stands [below] the top of the
  /// view. This ends any other scrolling.
  void _place(int sentence, double below, {double part = 0, bool atOnce = false}) {
    _arrives = null;
    final place = _find(sentence);
    final position = _scroll.position;
    if (place == null) {
      // Too far to scroll there: the text is laid out anew around it.
      final row = _rowOf(sentence);
      if (row == _anchor) {
        _scroll.move(() => position.jumpTo(math.max(-below, position.minScrollExtent)));
      } else {
        // The offsets change their meaning with the anchor, in the same frame.
        _scroll.move(() => position.jumpTo(position.pixels));
        position.correctPixels(-below);
        setState(() => _anchor = row);
      }
      _arrives = () {
        // Not a second time: a row that is not there now will not be.
        if (_find(sentence) != null) _place(sentence, below, part: part, atOnce: true);
      };
      _settleAfterLayout();
      return;
    }
    final top = place.top + (place.bottom - place.top) * part;
    final target = math.max(position.pixels + top - below, position.minScrollExtent);
    _scroll.move(() {
      if (atOnce || MediaQuery.disableAnimationsOf(context)) {
        position.jumpTo(target);
      } else {
        unawaited(position.animateTo(target, duration: _followTime, curve: Curves.easeOutCubic));
      }
    });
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

  /// The listener moves the text, by hand or otherwise.
  void _leave() {
    _arrives = null;
    if (!_follows.value) return;
    // The text may get another shape before the next frame.
    _look();
    _follows.value = false;
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || _scroll.isMoving) return false;
    // The view itself moves without a finger and without a direction.
    final byHand = switch (notification) {
      UserScrollNotification(:final direction) => direction != ScrollDirection.idle,
      ScrollUpdateNotification(:final dragDetails) => dragDetails != null,
      _ => false,
    };
    if (byHand) _leave();
    if (!_follows.value) {
      _looks = true;
      _settleAfterLayout();
    }
    return false;
  }

  /// Remembers what is at the top: the first sentence that begins in the upper third, or else the
  /// place in the one that began above.
  void _look() {
    int? above;
    int? below;
    for (final index in _built.keys.toList()..sort()) {
      final BookTextPiece(:first, :end) = _rows[index];
      if (first == end || _find(first) == null) continue;
      var (low, high) = (first, end);
      while (low < high) {
        final middle = (low + high) ~/ 2;
        if (_find(middle)!.top >= _topFade) {
          high = middle;
        } else {
          low = middle + 1;
        }
      }
      if (low > first) above = low - 1;
      if (low == end) continue;
      below = low;
      break;
    }
    final next = below == null ? null : _find(below);
    final begun = above == null ? null : _find(above);
    if (next != null && (begun == null || next.top <= _scroll.position.viewportDimension / 3)) {
      _looked = (sentence: below!, part: 0, below: next.top);
    } else if (begun != null) {
      final part = (_topFade - begun.top) / (begun.bottom - begun.top);
      _looked = (sentence: above!, part: part.clamp(0, 1), below: _topFade);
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

/// Tells the moves of the view itself from those of a screen reader or a key, which come without the
/// notifications of a finger; and when a finger lets go.
class _BookScrollController extends ScrollController {
  _BookScrollController({required this.onMoved, required this.onReleased})
    : super(keepScrollOffset: false);

  /// Called before anything but the view and a finger moves the text.
  final VoidCallback onMoved;

  /// Called when a finger that has stopped a move of the view itself is lifted.
  final VoidCallback onReleased;

  /// Whether the view itself is about to move the text.
  bool get isMoving => _isMoving;
  bool _isMoving = false;

  /// Runs [move], a move of the view itself.
  void move(VoidCallback move) {
    _isMoving = true;
    try {
      move();
    } finally {
      _isMoving = false;
    }
  }

  void _onMove() {
    if (!_isMoving) onMoved();
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _BookScrollPosition(
    onMove: _onMove,
    onRelease: onReleased,
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
  );
}

class _BookScrollPosition extends ScrollPositionWithSingleContext {
  _BookScrollPosition({
    required this._onMove,
    required this._onRelease,
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
  });

  final VoidCallback _onMove;
  final VoidCallback _onRelease;

  /// Whether the finger on the text has stopped it on its way.
  bool _isStopped = false;

  @override
  ScrollHoldController hold(VoidCallback holdCancelCallback) {
    // A fling goes on by itself too, but as another activity.
    _isStopped = activity is DrivenScrollActivity;
    return super.hold(holdCancelCallback);
  }

  @override
  void goBallistic(double velocity) {
    final held = activity is HoldScrollActivity || activity is DragScrollActivity;
    super.goBallistic(velocity);
    if (held && _isStopped) {
      _isStopped = false;
      _onRelease();
    }
  }

  @override
  void jumpTo(double value) {
    if (value != pixels) _onMove();
    super.jumpTo(value);
  }

  @override
  Future<void> animateTo(double to, {required Duration duration, required Curve curve}) {
    if (to != pixels) _onMove();
    return super.animateTo(to, duration: duration, curve: curve);
  }
}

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
  final ValueNotifier<BookTextMarks> marked;
  final Map<int, BookTextRowState> built;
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
