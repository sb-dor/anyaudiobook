import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show UiButton;

/// The widest the content of these pages is drawn.
const double _maxWidth = 560;

/// A page that covers the tabs: a close button at the top left, the content, and the actions at
/// the bottom. Content that does not fit scrolls, and everything stays on one side of a fold that
/// separates the screen.
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.children,
    required this.actions,
    this.closeLabel,
    this.onClose,
    this.centered = false,
    super.key,
  });

  /// The content, from the top down.
  final List<Widget> children;

  /// The buttons at the bottom.
  final List<Widget> actions;

  /// What a screen reader says of the close button; no button without it.
  final String? closeLabel;

  /// Null while the page cannot be left.
  final VoidCallback? onClose;

  /// Whether the content stands in the middle of the height instead of at its top.
  final bool centered;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DisplayFeatureSubScreen(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (closeLabel case final String label)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: UiButton.icon(icon: Icons.close, label: label, onPressed: onClose),
                ),
              ),
            Expanded(
              // The width is bounded outside the scroll view: the height of the content is asked
              // at the width the scroll view has, and would come out short at a narrower one.
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: CustomScrollView(
                    slivers: <Widget>[
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (centered) const Spacer(),
                              ...children,
                              const Spacer(),
                              const SizedBox(height: 24),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 12,
                                children: actions,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The picture of a page about a file: a sheet of paper on a card.
class FileMark extends StatelessWidget {
  const FileMark({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: ExcludeSemantics(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.insert_drive_file_outlined, size: 30),
        ),
      ),
    );
  }
}
