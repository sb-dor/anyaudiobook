import 'package:anyaudiobook/_core/layout/device_kind.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// A lower window has no room for the drawing above the words.
const double _drawingMinHeight = 560;

/// The library before its first book.
class EmptyLibrary extends StatelessWidget {
  const EmptyLibrary({required this.title, required this.onAdd, this.fold, super.key});

  final String title;
  final VoidCallback onAdd;

  /// The fold that may run down the screen: everything stays on one side of it.
  final Rect? fold;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = Localization.of(context);
    final (emptyTitle, emptyText) = switch (deviceKindOf(context)) {
      DeviceKind.phone => (localization.libraryEmptyTitlePhone, localization.libraryEmptyTextPhone),
      DeviceKind.tablet => (
        localization.libraryEmptyTitleTablet,
        localization.libraryEmptyTextTablet,
      ),
      DeviceKind.mac => (localization.libraryEmptyTitleMac, localization.libraryEmptyTextMac),
    };
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.3,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: <Widget>[
                      if (constraints.maxHeight >= _drawingMinHeight)
                        const Align(alignment: Alignment.centerLeft, child: _Drawing()),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(
                              emptyTitle,
                              style: const TextStyle(
                                fontSize: 24,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            emptyText,
                            style: TextStyle(fontSize: 16, height: 1.5, color: colors.muted),
                          ),
                        ],
                      ),
                      UiButton.primary(
                        label: localization.libraryChooseFile,
                        icon: Icons.insert_drive_file_outlined,
                        onPressed: onAdd,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
    return switch (fold) {
      final Rect fold when fold.height > fold.width => Align(
        alignment: Alignment.centerLeft,
        child: LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            // What the content has to the left of the fold, whatever stands at its sides.
            width: fold.left - (MediaQuery.sizeOf(context).width - constraints.maxWidth),
            child: content,
          ),
        ),
      ),
      _ => content,
    };
  }
}

/// A book not there yet: an outline with lines, one of them the voice's.
class _Drawing extends StatelessWidget {
  const _Drawing();

  static const List<double> _lines = <double>[1, .9, 1, .82, .58];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: CustomPaint(
        foregroundPainter: _DashedOutline(colors.muted),
        child: Container(
          width: 168,
          height: 236,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: <Widget>[
              for (final (index, width) in _lines.indexed)
                FractionallySizedBox(
                  widthFactor: width,
                  child: SizedBox(
                    height: 6,
                    child: ColoredBox(color: index == 2 ? colors.voice : colors.line),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A rounded rectangle drawn in dashes.
class _DashedOutline extends CustomPainter {
  const _DashedOutline(this.color);

  final Color color;

  static const double _width = 2;
  static const double _dash = 6;
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius((Offset.zero & size).deflate(_width / 2), const Radius.circular(8)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width;
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += _dash + _gap) {
        canvas.drawPath(metric.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutline oldDelegate) => oldDelegate.color != color;
}
