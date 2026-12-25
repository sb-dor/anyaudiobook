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

  @override
  void didUpdateWidget(ChaptersPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.current != oldWidget.current) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bringIntoSight());
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// Scrolls just as far as it takes to see the chapter that is read.
  void _bringIntoSight() {
    final position = _scroll?.positions.singleOrNull;
    if (!mounted || position == null) return;
    final top = widget.padding.top + widget.current * _rowHeight;
    final lowest = math.min(top, top + _rowHeight - position.viewportDimension);
    final target = math.min(math.max(position.pixels, lowest), top);
    position.jumpTo(math.min(math.max(0, target), position.maxScrollExtent));
  }

  /// Where the list begins: with the chapter that is read a little below the top.
  double _startIn(double height) {
    final all = widget.padding.vertical + widget.chapters.length * _rowHeight;
    final wanted = widget.padding.top + (widget.current - 2) * _rowHeight;
    return wanted.clamp(0, math.max(0, all - height));
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    _rowHeight = math.max(48, scaler.scale(_titleSize) * _titleHeight * 2 + 8);
    // As wide as the longest number.
    final digits = '${widget.chapters.length}'.length;
    final numberWidth = math.max<double>(20, scaler.scale(_titleSize) * .68 * digits);
    return LayoutBuilder(
      builder: (context, constraints) => ListView.builder(
        controller: _scroll ??= ScrollController(
          initialScrollOffset: _startIn(constraints.maxHeight),
        ),
        padding: widget.padding,
        itemExtent: _rowHeight,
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
