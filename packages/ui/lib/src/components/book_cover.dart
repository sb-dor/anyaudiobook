import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ui/src/theme/theme.dart';

const List<Color> _coverColors = <Color>[
  Color(0xFF1E4A40),
  Color(0xFF8A302C),
  Color(0xFF26406E),
  Color(0xFF54407A),
  Color(0xFF2F3B43),
];

/// The widths of the drawn lines, as parts of the cover's width inside its padding.
const List<double> _lineWidths = <double>[1, .92, 1, .84, .96, .6];

const Color _lineColor = Color(0x47FFFFFF);
const Color _titleColor = Color(0xFFFFFFFF);

/// A narrower cover has no room for a title.
const double _titleMinCoverWidth = 84;
const double _titleLineHeight = 1.18;

/// A drawn cover: a solid colour, the title, and six lines, one of them yellow at the reading
/// position.
///
/// It is decoration to a screen reader at every width: whatever shows it names the book itself.
///
/// It takes the width its parent gives, which must be bounded, and is one and a half times as tall.
class BookCover extends StatelessWidget {
  const BookCover({required this.title, required this.colorIndex, this.progress = 0, super.key});

  final String title;

  /// Which of the cover colours to use; any number, they go round.
  final int colorIndex;

  /// How much of the book is read, from 0 to 1. No line is yellow before the start or at the end.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final voice = context.colors.voice;
    final current = progress > 0 && progress < 1 ? (progress * _lineWidths.length).floor() : null;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final Size(:width, :height) = constraints.biggest;
            final padding = (width * .1).roundToDouble();
            final lineHeight = math.max(2, (width * .028).round()).toDouble();
            final lineGap = math.max(3, (width * .045).round()).toDouble();
            final fontSize = math.max(10, (width * .115).round()).toDouble();
            final linesHeight =
                _lineWidths.length * lineHeight + (_lineWidths.length - 1) * lineGap;
            final titleLines = math.max(
              1,
              (height - 2 * padding - linesHeight - lineGap) ~/ (fontSize * _titleLineHeight),
            );
            final hasTitle = width >= _titleMinCoverWidth;
            return ClipRRect(
              borderRadius: BorderRadius.circular(width < 120 ? 4 : 6),
              child: ColoredBox(
                color: _coverColors[colorIndex % _coverColors.length],
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    mainAxisAlignment: hasTitle
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (hasTitle)
                        Text(
                          title,
                          maxLines: titleLines,
                          overflow: TextOverflow.ellipsis,
                          // Part of the drawing: it is sized by the cover, not by the text setting.
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(
                            fontFamily: AppFonts.reading,
                            package: AppFonts.package,
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            height: _titleLineHeight,
                            color: _titleColor,
                          ),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: lineGap,
                        children: <Widget>[
                          for (final (index, widthFactor) in _lineWidths.indexed)
                            SizedBox(
                              height: lineHeight,
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: widthFactor,
                                child: ColoredBox(color: index == current ? voice : _lineColor),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
