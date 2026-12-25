import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/listening_bottom_panel.dart';
import 'package:anyaudiobook/listening/widgets/listening_fold_panel.dart';
import 'package:anyaudiobook/listening/widgets/listening_right_strip.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, SegmentedSwitch;

/// What a pane beside the text shows where there is room for one only.
enum ListeningPane { notes, chapters }

/// A part of the page that scrolls, with [padding] inside the scrolling.
typedef PaddedPart = Widget Function(EdgeInsets padding);

/// A strip this high holds the five buttons one above another, and there is room for the rest beside
/// it. In a lower one the tools stand beside the buttons.
const double _tallStrip = 480;

/// Windows with less height, or width, save on the space around things.
const double _roomyHeight = 700;
const double _wide = 600;

/// From this width on the chapters and the notes are wider too: the text is then no narrower than
/// just before.
const double _wideColumns = 1300;

/// With less width than this beside the strip, and as much more as large text takes, a pane has the
/// buttons under it: the switch, the time and the tools do not fit there.
const double _paneBesideStrip = 110;
const double _paneText = 7.5 * 14;

/// A half narrower than this, for the text or for a pane, saves on the space at its sides.
const double _narrowHalf = 290;

/// Arranges the parts of the player for the window: see [ListeningLayout]. It knows where the parts
/// stand and nothing of what is in them.
class ListeningLayoutView extends StatelessWidget {
  const ListeningLayoutView({
    required this.back,
    required this.title,
    required this.contents,
    required this.look,
    required this.text,
    required this.message,
    required this.chapters,
    required this.notes,
    required this.download,
    required this.pane,
    required this.onPaneChanged,
    super.key,
  });

  /// The way back, before [title], or over the chapters where they have a column.
  final Widget back;

  final Widget title;

  /// The button after [title] that shows the chapters where they have no place of their own.
  final Widget contents;

  /// The last button after [title].
  final Widget look;

  /// The text of the book. It is built in one place at a time and may keep its state by a
  /// `GlobalKey`.
  final PaddedPart text;

  /// Under the text; takes no room when there is nothing to say.
  final Widget message;

  final PaddedPart chapters;
  final PaddedPart notes;

  /// Stands in place of the buttons; `null` when they can be used.
  final Widget? download;

  final ListeningPane pane;
  final ValueChanged<ListeningPane> onPaneChanged;

  @override
  Widget build(BuildContext context) {
    final layout = context.listeningLayout;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final strip = switch (layout.controls) {
          ControlsPlace.rightEdge when download == null =>
            size.height >= _tallStrip ? _Strip.tall : _Strip.low,
          _ => _Strip.none,
        };
        return switch (layout.panes) {
          ListeningPanes.textOnly => _TextOnly(parts: this, size: size, strip: strip),
          ListeningPanes.textAndPane => _TextAndPane(
            parts: this,
            size: size,
            strip: strip,
            fold: layout.fold,
          ),
          ListeningPanes.chaptersTextNotes => _Columns(parts: this, size: size),
          ListeningPanes.foldAcross => _FoldAcross(parts: this, size: size, fold: layout.fold!),
        };
      },
    );
  }
}

/// The buttons at the right edge.
enum _Strip { none, tall, low }

/// [design] from the top of the window, or a little below what the system shows there.
double _below(BuildContext context, double design) =>
    math.max(design, MediaQuery.paddingOf(context).top + 4);

/// The text, and the buttons under it or at the right edge.
class _TextOnly extends StatelessWidget {
  const _TextOnly({required this.parts, required this.size, required this.strip});

  final ListeningLayoutView parts;
  final Size size;
  final _Strip strip;

  @override
  Widget build(BuildContext context) {
    final roomy = size.height >= _roomyHeight;
    final wide = roomy && size.width >= _wide;
    final (header, text) = switch (strip) {
      _Strip.tall => (
        const EdgeInsets.fromLTRB(8, 12, 8, 4),
        const EdgeInsets.fromLTRB(24, 14, 24, 32),
      ),
      _Strip.low => (
        const EdgeInsets.fromLTRB(8, 6, 8, 0),
        const EdgeInsets.fromLTRB(24, 8, 24, 24),
      ),
      _Strip.none when wide => (
        const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        const EdgeInsets.fromLTRB(40, 32, 40, 60),
      ),
      _Strip.none when roomy => (
        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        const EdgeInsets.fromLTRB(24, 20, 24, 40),
      ),
      _Strip.none => (
        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        const EdgeInsets.fromLTRB(20, 12, 20, 24),
      ),
    };
    final reading = SafeArea(
      right: strip == _Strip.none,
      bottom: strip != _Strip.none,
      child: _Reading(
        parts: parts,
        header: header,
        text: text,
        below: strip == _Strip.tall ? const _TimeAndTools(shown: ToolsShown.reading) : null,
      ),
    );
    if (strip != _Strip.none) {
      return Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: reading),
          ListeningRightStrip(low: strip == _Strip.low),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(child: reading),
        _Buttons(
          download: parts.download,
          maxHeight: size.height * .5,
          look: switch ((roomy, wide)) {
            (_, true) => BottomPanelLook.tablet,
            (true, _) => BottomPanelLook.phone,
            _ => BottomPanelLook.low,
          },
        ),
      ],
    );
  }
}

/// The text, and beside it a pane that shows the notes or the chapters. They meet at the fold, or in
/// the middle of the window. The buttons are with the pane.
class _TextAndPane extends StatelessWidget {
  const _TextAndPane({
    required this.parts,
    required this.size,
    required this.strip,
    required this.fold,
  });

  final ListeningLayoutView parts;
  final Size size;
  final _Strip strip;
  final Rect? fold;

  @override
  Widget build(BuildContext context) {
    final middle = size.width / 2;
    final left = math.min(fold?.left ?? middle, size.width);
    final right = math.min(fold?.right ?? middle, size.width);
    final inset = MediaQuery.paddingOf(context).right;
    final half = size.width - right;
    final beside =
        half - ListeningRightStrip.widthWithoutTools(low: size.height < _tallStrip, inset: inset);
    final fits = beside >= _paneBesideStrip + MediaQuery.textScalerOf(context).scale(1) * _paneText;
    final strip = fits ? this.strip : _Strip.none;
    final (header, text) = switch (size.height) {
      < _tallStrip => (
        EdgeInsets.fromLTRB(8, _below(context, 6), 8, 0),
        EdgeInsets.fromLTRB(left < _narrowHalf ? 16 : 24, 8, left < _narrowHalf ? 16 : 24, 24),
      ),
      _ when left < _narrowHalf => (
        EdgeInsets.fromLTRB(4, _below(context, 16), 4, 4),
        const EdgeInsets.fromLTRB(16, 16, 16, 32),
      ),
      >= _roomyHeight => (
        EdgeInsets.fromLTRB(12, _below(context, 28), 8, 4),
        const EdgeInsets.fromLTRB(28, 16, 32, 32),
      ),
      _ => (
        EdgeInsets.fromLTRB(16, _below(context, 16), 8, 4),
        const EdgeInsets.fromLTRB(32, 16, 40, 32),
      ),
    };
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: left,
          child: SafeArea(
            top: false,
            right: false,
            child: _Reading(parts: parts, hasContents: false, header: header, text: text),
          ),
        ),
        SizedBox(width: right - left),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: context.colors.line)),
              ),
              child: Row(
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _SwitchingPane(
                      parts: parts,
                      height: size.height,
                      isNarrow: (strip == _Strip.none ? half - inset : beside) < _narrowHalf,
                      strip: strip,
                    ),
                  ),
                  // The pane has room for the tools, and none to spare beside the buttons.
                  if (strip != _Strip.none)
                    ListeningRightStrip(low: strip == _Strip.low, hasTools: false),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The choice between the notes and the chapters, what is chosen, and under it what the strip has no
/// room for, or all the buttons.
class _SwitchingPane extends StatelessWidget {
  const _SwitchingPane({
    required this.parts,
    required this.height,
    required this.isNarrow,
    required this.strip,
  });

  final ListeningLayoutView parts;
  final double height;
  final bool isNarrow;
  final _Strip strip;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final low = height < _tallStrip;
    final roomy = height >= _roomyHeight;
    final sides = switch (height) {
      _ when isNarrow => 12.0,
      < _tallStrip => 16.0,
      >= _roomyHeight => 28.0,
      _ => 24.0,
    };
    final top = switch (height) {
      < _tallStrip => 6.0,
      >= _roomyHeight => 28.0,
      _ => 20.0,
    };
    final buttons = strip == _Strip.none;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: SafeArea(
            top: false,
            right: buttons,
            bottom: !buttons,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(sides, _below(context, top), sides, low ? 8 : 14),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SegmentedSwitch<ListeningPane>(
                      shrinksLabels: true,
                      segments: <ListeningPane, String>{
                        ListeningPane.notes: localization.notesTitle,
                        ListeningPane.chapters: localization.bookChapters,
                      },
                      selected: parts.pane,
                      onChanged: parts.onPaneChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: switch (parts.pane) {
                    ListeningPane.notes => parts.notes(EdgeInsets.fromLTRB(sides, 0, sides, 20)),
                    ListeningPane.chapters => parts.chapters(
                      EdgeInsets.fromLTRB(math.max(4, sides - 12), 0, math.max(4, sides - 12), 20),
                    ),
                  },
                ),
                if (!buttons) _TimeAndTools(shown: low ? ToolsShown.all : ToolsShown.reading),
              ],
            ),
          ),
        ),
        if (buttons)
          _Buttons(
            download: parts.download,
            maxHeight: height * .5,
            look: switch (isNarrow) {
              true => BottomPanelLook.narrowPane,
              _ when roomy => BottomPanelLook.pane,
              _ => BottomPanelLook.low,
            },
          ),
      ],
    );
  }
}

/// The chapters, the text with the buttons under it, and the notes.
class _Columns extends StatelessWidget {
  const _Columns({required this.parts, required this.size});

  final ListeningLayoutView parts;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final line = BorderSide(color: context.colors.line);
    final inset = MediaQuery.paddingOf(context);
    final wide = size.width >= _wideColumns;
    return Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          width: (wide ? 288 : 272) + inset.left,
          child: ListeningSurface(
            border: Border(right: line),
            child: SafeArea(
              top: false,
              right: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(12, _below(context, 28), 8, 12),
                    child: Row(
                      spacing: 4,
                      children: <Widget>[
                        parts.back,
                        Expanded(child: _ColumnTitle(localization.bookChapters)),
                      ],
                    ),
                  ),
                  Expanded(child: parts.chapters(const EdgeInsets.fromLTRB(8, 0, 8, 16))),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            removeRight: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: _Reading(
                    parts: parts,
                    hasBack: false,
                    hasContents: false,
                    header: EdgeInsets.fromLTRB(32, _below(context, 24), 16, 4),
                    text: wide
                        ? const EdgeInsets.fromLTRB(48, 28, 48, 60)
                        : const EdgeInsets.fromLTRB(40, 20, 40, 48),
                  ),
                ),
                _Buttons(
                  download: parts.download,
                  maxHeight: size.height * .5,
                  look: wide ? BottomPanelLook.wideColumn : BottomPanelLook.column,
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: (wide ? 340 : 300) + inset.right,
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border(left: line)),
            child: SafeArea(
              top: false,
              left: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 24 : 20,
                      _below(context, 32),
                      wide ? 24 : 20,
                      14,
                    ),
                    child: _ColumnTitle(localization.listeningChapterNotes),
                  ),
                  Expanded(
                    child: parts.notes(EdgeInsets.fromLTRB(wide ? 24 : 20, 0, wide ? 24 : 20, 32)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ColumnTitle extends StatelessWidget {
  const _ColumnTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
  );
}

/// The text above a fold that runs across, the buttons on all of what is below it.
class _FoldAcross extends StatelessWidget {
  const _FoldAcross({required this.parts, required this.size, required this.fold});

  final ListeningLayoutView parts;
  final Size size;
  final Rect fold;

  @override
  Widget build(BuildContext context) {
    final top = math.min(fold.top, size.height);
    final bottom = math.min(fold.bottom, size.height);
    final (header, text) = switch (size.width) {
      _ when top < _tallStrip / 2 => (
        const EdgeInsets.fromLTRB(8, 6, 8, 0),
        const EdgeInsets.fromLTRB(24, 8, 24, 24),
      ),
      >= _wide => (
        const EdgeInsets.fromLTRB(16, 16, 16, 4),
        const EdgeInsets.fromLTRB(48, 12, 48, 36),
      ),
      _ => (
        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        const EdgeInsets.fromLTRB(24, 12, 24, 24),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: top,
          child: SafeArea(
            bottom: false,
            child: _Reading(parts: parts, header: header, text: text),
          ),
        ),
        SizedBox(height: bottom - top),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: switch (parts.download) {
              null => const ListeningFoldPanel(),
              final download => _DownloadPanel(download: download),
            },
          ),
        ),
      ],
    );
  }
}

/// The title of the book, the text, and what is under it.
class _Reading extends StatelessWidget {
  const _Reading({
    required this.parts,
    required this.header,
    required this.text,
    this.hasBack = true,
    this.hasContents = true,
    this.below,
  });

  final ListeningLayoutView parts;

  /// Around the title.
  final EdgeInsets header;

  /// Around the text.
  final EdgeInsets text;

  final bool hasBack;

  /// Whether the button for the chapters is needed: nothing beside the text shows them.
  final bool hasContents;

  final Widget? below;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Padding(
        padding: header,
        child: Row(
          spacing: 4,
          children: <Widget>[
            if (hasBack) parts.back,
            Expanded(child: parts.title),
            if (hasContents) parts.contents,
            parts.look,
          ],
        ),
      ),
      Expanded(child: parts.text(text)),
      parts.message,
      ?below,
    ],
  );
}

/// What a strip has no room for.
class _TimeAndTools extends StatelessWidget {
  const _TimeAndTools({required this.shown});

  /// The tools that are not in the strip.
  final ToolsShown shown;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: <Widget>[
        const ChapterTimeBar(),
        ListeningTools(direction: Axis.horizontal, shown: shown),
      ],
    ),
  );
}

/// The buttons along the bottom, or the [download] in their place. Both scroll in a window that is
/// too low for them.
class _Buttons extends StatelessWidget {
  const _Buttons({required this.download, required this.maxHeight, required this.look});

  final Widget? download;

  /// Of the [download]; the buttons may take a little more.
  final double maxHeight;

  final BottomPanelLook look;

  @override
  Widget build(BuildContext context) => switch (download) {
    null => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight * 1.25),
      child: ListeningBottomPanel(look: look),
    ),
    final download => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: _DownloadPanel(download: download, border: true),
    ),
  };
}

class _DownloadPanel extends StatelessWidget {
  const _DownloadPanel({required this.download, this.border = false});

  final Widget download;

  /// Whether there is a line towards the text.
  final bool border;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return ListeningSurface(
      border: border ? Border(top: BorderSide(color: context.colors.line)) : const Border(),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24 + inset.left,
          16,
          24 + inset.right,
          math.max(12, inset.bottom),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: listeningPanelWidth),
            child: download,
          ),
        ),
      ),
    );
  }
}
