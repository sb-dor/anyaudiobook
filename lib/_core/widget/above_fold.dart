import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:material_ui/material_ui.dart';

/// Less than this below the fold has no room for a button.
const double _minActionsHeight = 72;

/// A page over a fold that runs across: the content above it, where it scrolls, and what is done
/// with it below, by the thumbs and the tabs. Nothing stands on the [fold] itself. Where the part
/// above has no room for a page, all of it stands below, as [standsAbove] tells.
///
/// It fills the page from the top of the window, and keeps clear of the system's insets.
class AboveFold extends StatelessWidget {
  const AboveFold({
    required this.fold,
    required this.actions,
    required this.contentBuilder,
    super.key,
  });

  final Rect fold;

  /// Stands below the fold, and scrolls where there is little room.
  final Widget actions;

  /// Builds the content. Where the [actions] do not stand below the fold, `hasActions` tells that the
  /// content has to offer them itself.
  // ignore: avoid_positional_boolean_parameters
  final Widget Function(BuildContext context, bool hasActions) contentBuilder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      final top = math.min(fold.top, height);
      final bottom = math.min(fold.bottom, height);
      if (!standsAbove(fold, height)) {
        return Padding(
          padding: EdgeInsets.only(top: bottom),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: SafeArea(
              bottom: false,
              child: Builder(builder: (context) => contentBuilder(context, true)),
            ),
          ),
        );
      }
      final hasRoom = height - bottom - MediaQuery.paddingOf(context).bottom >= _minActionsHeight;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: top,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: SafeArea(
                child: Builder(builder: (context) => contentBuilder(context, !hasRoom)),
              ),
            ),
          ),
          SizedBox(height: bottom - top),
          if (hasRoom)
            Expanded(
              child: SafeArea(
                top: false,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: SizedBox(width: double.infinity, child: actions),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
