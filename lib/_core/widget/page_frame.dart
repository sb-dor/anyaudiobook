import 'package:anyaudiobook/_core/widget/beside_fold.dart';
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
    this.tight = false,
    super.key,
  });

  /// The content, from the top down.
  final List<Widget> children;

  /// The buttons at the bottom, if there are any.
  final List<Widget> actions;

  /// What a screen reader says of the close button; no button without it.
  final String? closeLabel;

  /// Null while the page cannot be left.
  final VoidCallback? onClose;

  /// Whether the content stands in the middle of the height instead of at its top.
  final bool centered;

  /// Whether the actions stand closer to the content and to the bottom, where height is short.
  final bool tight;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageSide(
      child: SafeArea(
        // The content scrolls behind the system's bar at the bottom, and ends above it.
        bottom: false,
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
                          padding: EdgeInsets.fromLTRB(
                            24,
                            8,
                            24,
                            (tight ? 16 : 28) + MediaQuery.paddingOf(context).bottom,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              if (centered) const Spacer(),
                              ...children,
                              const Spacer(),
                              if (actions.isNotEmpty) ...<Widget>[
                                SizedBox(height: tight ? 12 : 24),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  spacing: 12,
                                  children: actions,
                                ),
                              ],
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
