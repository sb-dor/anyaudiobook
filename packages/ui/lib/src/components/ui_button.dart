import 'package:material_ui/material_ui.dart';
import 'package:ui/src/theme/theme.dart';

enum _Variant { primary, secondary, icon }

/// The app's button.
class UiButton extends StatelessWidget {
  /// The main action of a screen, filled with ink. Yellow is left to the voice.
  const UiButton.primary({required this.label, required this.onPressed, this.icon, super.key})
    : _variant = _Variant.primary,
      filled = false;

  /// A second action, outlined; [filled] with the colour of a surface, where it stands alone on
  /// the background.
  const UiButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.filled = false,
    super.key,
  }) : _variant = _Variant.secondary;

  /// An icon alone; [label] is what a screen reader says and the tooltip shows.
  const UiButton.icon({
    required IconData this.icon,
    required this.label,
    required this.onPressed,
    super.key,
  }) : _variant = _Variant.icon,
       filled = false;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  final IconData? icon;

  /// Whether a secondary button has a fill.
  final bool filled;

  final _Variant _variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: 0);
    return switch (_variant) {
      _Variant.primary => FilledButton(
        onPressed: onPressed,
        style: _style(
          minHeight: 56,
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: text?.copyWith(fontSize: 17),
        ),
        child: _Content(label: label, icon: icon, iconSize: 22, gap: 10),
      ),
      _Variant.secondary => OutlinedButton(
        onPressed: onPressed,
        style:
            _style(
              minHeight: 48,
              radius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              textStyle: text?.copyWith(fontSize: 15),
            ).copyWith(
              backgroundColor: filled ? WidgetStatePropertyAll<Color>(colors.surface) : null,
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.disabled) ? null : colors.ink,
              ),
              side: WidgetStatePropertyAll<BorderSide>(BorderSide(color: colors.line, width: 1.5)),
            ),
        child: _Content(label: label, icon: icon, iconSize: 20, gap: 8),
      ),
      _Variant.icon => IconButton(
        onPressed: onPressed,
        tooltip: label,
        color: colors.ink,
        style: _style(minHeight: 48, minWidth: 48, radius: 14, padding: EdgeInsets.zero),
        icon: Icon(icon, size: 24),
      ),
    };
  }

  /// The sizes are the design's on every platform: desktop density would shrink them below a
  /// 48 px touch target.
  static ButtonStyle _style({
    required double minHeight,
    required double radius,
    required EdgeInsets padding,
    double minWidth = 64,
    TextStyle? textStyle,
  }) => ButtonStyle(
    minimumSize: WidgetStatePropertyAll<Size>(Size(minWidth, minHeight)),
    padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(padding),
    shape: WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    ),
    textStyle: textStyle == null ? null : WidgetStatePropertyAll<TextStyle>(textStyle),
    visualDensity: VisualDensity.standard,
    tapTargetSize: MaterialTapTargetSize.padded,
  );
}

class _Content extends StatelessWidget {
  const _Content({
    required this.label,
    required this.icon,
    required this.iconSize,
    required this.gap,
  });

  final String label;
  final IconData? icon;
  final double iconSize;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: gap,
    children: <Widget>[
      if (icon case final IconData icon) Icon(icon, size: iconSize),
      Flexible(
        // One word would break where it has no room: it shrinks.
        child: label.contains(' ')
            ? Text(label, textAlign: TextAlign.center)
            : FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ),
    ],
  );
}
