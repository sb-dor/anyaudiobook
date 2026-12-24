import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The letters from [start] to before [end] on a [color].
typedef SentenceMark = ({int start, int end, Color color});

/// Colours behind the lines of its child, a [RichText].
class SentenceMarks extends SingleChildRenderObjectWidget {
  const SentenceMarks({
    required this.marks,
    required this.lineHeight,
    required RichText super.child,
    super.key,
  });

  final List<SentenceMark> marks;

  /// How high the colour is behind a line, whose middle is also its own.
  final double lineHeight;

  @override
  RenderSentenceMarks createRenderObject(BuildContext context) =>
      RenderSentenceMarks(marks: marks, lineHeight: lineHeight);

  @override
  void updateRenderObject(BuildContext context, covariant RenderSentenceMarks renderObject) =>
      renderObject
        ..marks = marks
        ..lineHeight = lineHeight;
}

/// Paints [SentenceMarks], and tells where the lines are.
class RenderSentenceMarks extends RenderProxyBox {
  RenderSentenceMarks({required this._marks, required this._lineHeight});

  List<SentenceMark> get marks => _marks;
  List<SentenceMark> _marks;
  set marks(List<SentenceMark> value) {
    _marks = value;
    markNeedsPaint();
  }

  double get lineHeight => _lineHeight;
  double _lineHeight;
  set lineHeight(double value) {
    if (value == _lineHeight) return;
    _lineHeight = value;
    markNeedsPaint();
  }

  /// The part of each line that holds the letters from [start] to before [end].
  List<Rect> _linesOf(int start, int end) {
    final lines = <Rect>[];
    for (final box in (child! as RenderParagraph).getBoxesForSelection(
      TextSelection(baseOffset: start, extentOffset: end),
      boxHeightStyle: BoxHeightStyle.max,
    )) {
      final rect = box.toRect();
      // A line of mixed directions has several boxes.
      if (lines.isNotEmpty && (lines.last.center.dy - rect.center.dy).abs() < 1) {
        lines.last = lines.last.expandToInclude(rect);
      } else {
        lines.add(rect);
      }
    }
    return lines;
  }

  /// All the lines of [range].
  Rect rectOf(TextRange range) {
    final lines = _linesOf(range.start, range.end);
    return lines.isEmpty ? Rect.zero : lines.reduce((all, line) => all.expandToInclude(line));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final (:start, :end, :color) in _marks) {
      final paint = Paint()..color = color;
      for (final line in _linesOf(start, end)) {
        final rect = Rect.fromCenter(
          center: line.center,
          width: line.width,
          height: _lineHeight,
        ).shift(offset);
        context.canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), paint);
      }
    }
    super.paint(context, offset);
  }
}
