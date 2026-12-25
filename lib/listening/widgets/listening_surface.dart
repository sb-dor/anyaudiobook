import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// What stands on it along the bottom gets no wider.
const double listeningPanelWidth = 600;

/// The ground of the buttons, with a line towards the text.
class ListeningSurface extends StatelessWidget {
  const ListeningSurface({required this.border, required this.child, super.key});

  final Border border;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(color: context.colors.surface, shape: border, child: child);
}
