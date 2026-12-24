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
                              localization.libraryEmptyTitle,
                              style: const TextStyle(
                                fontSize: 24,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            localization.libraryEmptyText,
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
      child: Container(
        width: 168,
        height: 236,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: colors.muted, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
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
    );
  }
}
