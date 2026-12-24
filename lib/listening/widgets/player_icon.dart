import 'package:flutter/widgets.dart';

/// The line icons of the player, as the screens draw them.
enum PlayerIcons {
  previousParagraph([
    [(12, 5), (5, 12), (12, 19)],
    [(19, 5), (12, 12), (19, 19)],
  ]),
  previousSentence([
    [(15, 5), (8, 12), (15, 19)],
  ]),
  nextSentence([
    [(9, 5), (16, 12), (9, 19)],
  ]),
  nextParagraph([
    [(5, 5), (12, 12), (5, 19)],
    [(12, 5), (19, 12), (12, 19)],
  ]),
  play([
    [(8, 5.5), (8, 18.5), (18.5, 12), (8, 5.5)],
  ]),
  pause([
    [(9, 6), (9, 18)],
    [(15, 6), (15, 18)],
  ]),
  voice([
    [(4, 10), (4, 14)],
    [(8, 7), (8, 17)],
    [(12, 4), (12, 20)],
    [(16, 8), (16, 16)],
    [(20, 10.5), (20, 13.5)],
  ]),
  timer([]),
  check([
    [(5, 12.5), (9.5, 17), (19, 7.5)],
  ]);

  const PlayerIcons(this._lines);

  /// The corners of each line on a 24 by 24 grid.
  final List<List<(double, double)>> _lines;

  Path get _path {
    final path = Path();
    if (this == timer) {
      // A moon.
      return path
        ..moveTo(19.5, 14.5)
        ..arcToPoint(const Offset(9.5, 4.5), radius: const Radius.circular(8))
        ..arcToPoint(
          const Offset(19.5, 14.5),
          radius: const Radius.circular(8),
          largeArc: true,
          clockwise: false,
        )
        ..close();
    }
    for (final [(x, y), ...rest] in _lines) {
      path.moveTo(x, y);
      for (final (x, y) in rest) {
        path.lineTo(x, y);
      }
    }
    return path;
  }
}

/// One of [PlayerIcons] in the ink of the text around it.
class PlayerIcon extends StatelessWidget {
  const PlayerIcon(
    this.icon, {
    required this.size,
    this.strokeWidth = 2,
    this.color,
    this.quarterTurns = 0,
    super.key,
  });

  final PlayerIcons icon;
  final double size;
  final double strokeWidth;

  /// `null` for the colour of the `IconTheme`.
  final Color? color;

  /// Clockwise: one turns left into up.
  final int quarterTurns;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: quarterTurns,
    child: CustomPaint(
      size: Size.square(size),
      painter: _PlayerIconPainter(
        icon: icon,
        color: color ?? IconTheme.of(context).color!,
        strokeWidth: strokeWidth,
      ),
    ),
  );
}

class _PlayerIconPainter extends CustomPainter {
  const _PlayerIconPainter({required this.icon, required this.color, required this.strokeWidth});

  final PlayerIcons icon;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        icon._path,
        Paint()
          ..style = icon == PlayerIcons.play ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_PlayerIconPainter oldDelegate) =>
      icon != oldDelegate.icon ||
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth;
}
