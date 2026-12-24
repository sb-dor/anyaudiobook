import 'package:material_ui/material_ui.dart';
import 'package:ui/src/theme/theme.dart';

/// A choice between a few things shown side by side, such as Notes and Chapters.
class SegmentedSwitch<T> extends StatelessWidget {
  const SegmentedSwitch({
    required this.segments,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// The label of each value, in the order shown.
  final Map<T, String> segments;

  final T selected;

  /// Called with another value than [selected].
  final ValueChanged<T> onChanged;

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
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(12);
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
              decoration: BoxDecoration(
                color: selected ? theme.colorScheme.primary : null,
                borderRadius: radius,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        color: selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
