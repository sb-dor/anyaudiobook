import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The tabs of the app, in the order shown.
enum HomeTab { library, notes, voices }

/// The tab bar: along the bottom, or a strip at the right or left edge of the window.
class HomeTabs extends StatelessWidget {
  const HomeTabs({
    required this.place,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final TabsPlace place;
  final HomeTab selected;
  final ValueChanged<HomeTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final localization = Localization.of(context);
    final inset = MediaQuery.paddingOf(context);
    final line = BorderSide(color: colors.line);
    final items = <Widget>[
      for (final tab in HomeTab.values)
        _Tab(
          tab: tab,
          label: switch (tab) {
            HomeTab.library => localization.libraryTitle,
            HomeTab.notes => localization.notesTitle,
            HomeTab.voices => localization.voicesTitle,
          },
          selected: tab == selected,
          onTap: () => onSelected(tab),
        ),
    ];
    return switch (place) {
      TabsPlace.bottom => Material(
        color: colors.surface,
        shape: Border(top: line),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            _bottomMargin + inset.left,
            6,
            _bottomMargin + inset.right,
            math.max(22, inset.bottom),
          ),
          child: _BottomRow(children: items),
        ),
      ),
      TabsPlace.rightEdge || TabsPlace.leftRail => Material(
        color: colors.surface,
        shape: place == TabsPlace.rightEdge ? Border(left: line) : Border(right: line),
        child: _SideStrip(place: place, inset: inset, children: items),
      ),
    };
  }
}

/// The margin at each end of the tabs at the bottom.
const double _bottomMargin = 16;

/// The tabs beside each other, all as wide. A fold that runs down divides them: each side has as many
/// as its share of the width has room for, and none stands on the fold.
class _BottomRow extends StatelessWidget {
  const _BottomRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = [for (final child in children) Expanded(child: child)];
    final fold = context.listeningLayout.fold;
    if (fold == null || fold.width > fold.height) return Row(children: wide);
    final inset = MediaQuery.paddingOf(context);
    final start = _bottomMargin + inset.left;
    final end = MediaQuery.sizeOf(context).width - _bottomMargin - inset.right;
    final left = math.max<double>(0, fold.left - start);
    final right = math.max<double>(0, end - fold.right);
    final count = (wide.length * left / (left + right)).round();
    return Row(
      children: <Widget>[
        SizedBox(
          width: left,
          child: Row(children: wide.sublist(0, count)),
        ),
        const Spacer(),
        SizedBox(
          width: right,
          child: Row(children: wide.sublist(count)),
        ),
      ],
    );
  }
}

/// The tabs one above another, at the right or left edge.
class _SideStrip extends StatelessWidget {
  const _SideStrip({required this.place, required this.inset, required this.children});

  final TabsPlace place;
  final EdgeInsets inset;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final right = place == TabsPlace.rightEdge;
    final side = right ? inset.right : inset.left;
    // Within the inset the tabs stand in the middle of the height, clear of what is at its ends.
    // Beside it they start below the top.
    final shared = tabsShareInset(side);
    final column = Column(
      mainAxisAlignment: shared ? MainAxisAlignment.center : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: children,
    );
    final vertical = math.max<double>(24, math.max(inset.top, inset.bottom));
    final padding = shared
        ? EdgeInsets.symmetric(horizontal: 8, vertical: vertical)
        : EdgeInsets.fromLTRB(
            8 + (right ? 0 : side),
            math.max(right ? 72 : 24, inset.top),
            8 + (right ? side : 0),
            math.max(24, inset.bottom),
          );
    return SizedBox(
      width: sideStripWidth(side),
      // Scrolls in a window too low for the three of them.
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, constraints.maxHeight - padding.vertical),
            ),
            child: column,
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.label, required this.selected, required this.onTap});

  final HomeTab tab;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.ink : colors.muted;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 72, minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: <Widget>[
                  CustomPaint(
                    size: const Size.square(24),
                    painter: _TabIconPainter(tab: tab, color: color, selected: selected),
                  ),
                  // A long word in large text shrinks to the width instead of breaking.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 12,
                        letterSpacing: 0,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The line icons of the screens, on their 24 by 24 grid.
class _TabIconPainter extends CustomPainter {
  const _TabIconPainter({required this.tab, required this.color, required this.selected});

  final HomeTab tab;
  final Color color;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final path = switch (tab) {
      // Books on a shelf.
      HomeTab.library =>
        Path()
          ..moveTo(5, 4)
          ..relativeLineTo(0, 16)
          ..moveTo(10, 4)
          ..relativeLineTo(0, 16)
          ..moveTo(14, 4.5)
          ..relativeLineTo(5, 15),
      // A pencil.
      HomeTab.notes =>
        Path()
          ..moveTo(4, 20)
          ..relativeLineTo(1, -4.5)
          ..lineTo(16, 4.5)
          ..relativeLineTo(3.5, 3.5)
          ..lineTo(8.5, 19)
          ..close(),
      // A sound wave.
      HomeTab.voices =>
        Path()
          ..moveTo(4, 10)
          ..relativeLineTo(0, 4)
          ..moveTo(8, 7)
          ..relativeLineTo(0, 10)
          ..moveTo(12, 4)
          ..relativeLineTo(0, 16)
          ..moveTo(16, 8)
          ..relativeLineTo(0, 8)
          ..moveTo(20, 10.5)
          ..relativeLineTo(0, 3),
    };
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2.4 : 1.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
  }

  @override
  bool shouldRepaint(_TabIconPainter oldDelegate) =>
      tab != oldDelegate.tab || color != oldDelegate.color || selected != oldDelegate.selected;
}
