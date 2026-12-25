import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/widget/above_fold.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:material_ui/material_ui.dart';

/// A tab's screen: its title at the top left, clear of the status bar and cutouts.
class TitledScreen extends StatelessWidget {
  const TitledScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    // The wide layout with tabs on the left has a larger title.
    final layout = context.listeningLayout;
    final content = Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: layout.tabs == TabsPlace.leftRail ? 34 : 30,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      body: switch (layout.fold) {
        final Rect fold when fold.width > fold.height => AboveFold(
          fold: fold,
          actions: const SizedBox.shrink(),
          contentBuilder: (_, _) => content,
        ),
        _ => SafeArea(child: BesideFold(child: content)),
      },
    );
  }
}
