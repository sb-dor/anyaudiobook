import 'package:material_ui/material_ui.dart';
import 'package:ui/src/theme/theme.dart';

/// A choice between a few things shown side by side, such as Notes and Chapters.
class SegmentedSwitch<T> extends StatelessWidget {
  const SegmentedSwitch({
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.shrinksLabels = false,
    super.key,
  });

  /// The label of each value, in the order shown.
  final Map<T, String> segments;

  final T selected;

  /// Called with another value than [selected].
  final ValueChanged<T> onChanged;

  /// Whether a label that does not fit gets smaller, for a narrow place and labels of one word:
  /// otherwise it goes on in a second line. The room to touch stays the same.
  final bool shrinksLabels;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colors.line, width: 1.5),
      ),
      child: Padding(
        // With the 2 px around each segment's fill: 3 px at every side inside the border.
        padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 2.5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: <Widget>[
            for (final MapEntry(key: value, value: label) in segments.entries)
              Flexible(
                child: _Segment(
                  label: label,
                  selected: value == selected,
                  shrinks: shrinksLabels,
                  onTap: () {
                    if (value != selected) onChanged(value);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.shrinks,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool shrinks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(12);
    final text = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: selected ? colors.surface : colors.ink,
        ),
      ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          // 48 px to touch, 44 px filled.
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Ink(
              decoration: BoxDecoration(color: selected ? colors.ink : null, borderRadius: radius),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: shrinks ? FittedBox(fit: BoxFit.scaleDown, child: text) : text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
