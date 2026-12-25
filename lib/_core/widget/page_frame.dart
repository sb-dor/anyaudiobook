import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/widget/above_fold.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show UiButton;

/// The widest the content of these pages is drawn.
const double _maxWidth = 560;

/// A page that covers the tabs: a close button at the top left, the content, and the actions at
/// the bottom. Content that does not fit scrolls, and everything stays on one side of a fold that
/// separates the screen; below one that runs across stand the actions.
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
  Widget build(BuildContext context) {
    final fold = context.listeningLayout.fold;
    final above =
        actions.isNotEmpty &&
        fold != null &&
        fold.width > fold.height &&
        pageSideOf(context)?.top == 0;
    return Scaffold(
      body: above
          ? AboveFold(
              fold: fold,
              actions: _Actions(actions),
              contentBuilder: (context, hasActions) => _Content(this, hasActions: hasActions),
            )
          : PageSide(child: _Content(this)),
    );
  }
}

/// The buttons of a page, one under another.
class _Actions extends StatelessWidget {
  const _Actions(this.actions);

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: actions);
}

/// The close button and what scrolls below it.
class _Content extends StatelessWidget {
  const _Content(this.page, {this.hasActions = true});

  final PageFrame page;

  /// Whether the actions are here, and not below a fold.
  final bool hasActions;

  @override
  Widget build(BuildContext context) => SafeArea(
    // The content scrolls behind the system's bar at the bottom, and ends above it.
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (page.closeLabel case final String label)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: UiButton.icon(icon: Icons.close, label: label, onPressed: page.onClose),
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
                        (page.tight ? 16 : 28) + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (page.centered) const Spacer(),
                          ...page.children,
                          const Spacer(),
                          if (hasActions && page.actions.isNotEmpty) ...<Widget>[
                            SizedBox(height: page.tight ? 12 : 24),
                            _Actions(page.actions),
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
  );
}
