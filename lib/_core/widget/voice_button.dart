import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext;

/// Lets the voice read: the yellow button with the sign of playing.
class VoiceButton extends StatelessWidget {
  const VoiceButton({
    required this.label,
    required this.onPressed,
    this.shrinksLabel = false,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  /// Whether large text shrinks to the width there is, instead of going on in a second line.
  final bool shrinksLabel;

  @override
  Widget build(BuildContext context) {
    final text = Text(label);
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: context.colors.voice,
        // Ink of the day: the yellow is light in both themes.
        foregroundColor: AppColors.light.ink,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.fromLTRB(14, 8, 20, 8),
        shape: const StadiumBorder(),
        visualDensity: VisualDensity.standard,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0),
      ),
      icon: const Icon(Icons.play_arrow_rounded, size: 22),
      label: shrinksLabel ? FittedBox(fit: BoxFit.scaleDown, child: text) : text,
    );
  }
}
