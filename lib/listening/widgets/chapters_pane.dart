import 'dart:math' as math;

import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

const double _titleSize = 15;
const double _titleHeight = 1.3;

/// The chapters of a book, with the one that is read marked and in sight. It fills the room it gets.
class ChaptersPane extends StatefulWidget {
  const ChaptersPane({
    required this.chapters,
    required this.current,
    required this.onOpened,
    this.padding = const EdgeInsets.fromLTRB(12, 0, 12, 20),
    super.key,
  });

  final List<BookChapter> chapters;

  /// The place of the chapter that is read.
  final int current;

  final ValueChanged<BookChapter> onOpened;
  final EdgeInsets padding;

  @override
  State<ChaptersPane> createState() => _ChaptersPaneState();
}

class _ChaptersPaneState extends State<ChaptersPane> {
  ScrollController? _scroll;

  /// Every row is as high as two lines of a title, so that a chapter far down a book of thousands is
  /// found without laying out those before it.
  double _rowHeight = 0;

  /// Of the list.
  double _height = 0;

  int _fingers = 0;

  /// The chapter that was read before the list was to move, until it has moved or was left alone.
  int? _readBefore;

  @override
  void didUpdateWidget(ChaptersPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current == oldWidget.current) return;
    _readBefore ??= oldWidget.current;
    _followAfterLayout();
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  ScrollPosition? get _position => _scroll?.positions.singleOrNull;

  double _topOf(int chapter) => widget.padding.top + chapter * _rowHeight;

  /// Whether any part of the row of [chapter] is seen.
  bool _isInSight(int chapter) {
    final position = _position;
    if (position == null) return false;
    final top = _topOf(chapter);
    return top + _rowHeight > position.pixels && top < position.pixels + _height;
  }

  /// The least move from [pixels] that shows the whole row of the chapter that is read.
  double _showing(double pixels) {
    final top = _topOf(widget.current);
    return math.min(math.max(pixels, top + _rowHeight - _height), top);
  }

  void _followAfterLayout() {
    if (_readBefore == null) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _follow())
      ..ensureVisualUpdate();
  }

  /// Goes to the chapter that is read, once no finger is on the list and it is still. Who has
  /// scrolled away from the one before looks for something there, and is left alone.
  void _follow() {
    final position = _position;
    final before = _readBefore;
    if (!mounted || position == null || before == null) return;
    if (_fingers > 0 || position.isScrollingNotifier.value) return;
    _readBefore = null;
    if (!_isInSight(before)) return;
    position.jumpTo(math.min(math.max(0, _showing(position.pixels)), position.maxScrollExtent));
  }

  void _liftFinger() {
    _fingers--;
    _followAfterLayout();
  }

  /// Takes the size of the list and of its rows. The chapter that is read stays in sight if it was:
  /// the list is laid out after this, so no frame is without it.
  void _measure(double height, double rowHeight) {
    if (height == _height && rowHeight == _rowHeight) return;
    final position = _position;
    final wasInSight = _isInSight(widget.current);
    _height = height;
    _rowHeight = rowHeight;
    if (wasInSight && position != null) {
      position.correctPixels(math.max(0, _showing(position.pixels)));
    }
  }

  /// Where the list begins: with the chapter that is read a little below the top, if there is room.
  double _start() {
    final all = widget.padding.vertical + widget.chapters.length * _rowHeight;
    final wanted = _showing(_topOf(widget.current - 2));
    return wanted.clamp(0, math.max(0, all - _height));
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final rowHeight = math.max<double>(48, scaler.scale(_titleSize) * _titleHeight * 2 + 8);
    // As wide as the longest number.
    final digits = '${widget.chapters.length}'.length;
    final numberWidth = math.max<double>(20, scaler.scale(_titleSize) * .68 * digits);
    return Listener(
      onPointerDown: (_) => _fingers++,
      onPointerUp: (_) => _liftFinger(),
      onPointerCancel: (_) => _liftFinger(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _measure(constraints.maxHeight, rowHeight);
          return NotificationListener<ScrollEndNotification>(
            onNotification: (_) {
              _followAfterLayout();
              return false;
            },
            child: ListView.builder(
              controller: _scroll ??= ScrollController(initialScrollOffset: _start()),
              padding: widget.padding,
              itemExtent: rowHeight,
              itemCount: widget.chapters.length,
              itemBuilder: (context, index) => _ChapterRow(
                number: index + 1,
                numberWidth: numberWidth,
                title: widget.chapters[index].title,
                isCurrent: index == widget.current,
                onTap: () => widget.onOpened(widget.chapters[index]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.number,
    required this.numberWidth,
    required this.title,
    required this.isCurrent,
    required this.onTap,
  });

  final int number;
  final double numberWidth;
  final String title;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = TextStyle(
      fontSize: _titleSize,
      height: _titleHeight,
      fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
      color: isCurrent ? colors.spokenInk : colors.ink,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isCurrent,
        child: Material(
          color: isCurrent ? colors.spokenBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                spacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: numberWidth,
                    child: Text(
                      '$number',
                      maxLines: 1,
                      softWrap: false,
                      style: isCurrent ? style : style.copyWith(color: colors.muted),
                    ),
                  ),
                  Expanded(
                    child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
