import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The widest the page is drawn where all of it stands in one column.
const double _maxWidth = 952;

/// From this height on, for text of the usual size, the title and the sample stay in sight while
/// the voices scroll below them.
const double _pinnedMinHeight = 640;

/// A lower window has no room for the voices below the rest.
const double _lowHeight = 480;
const double _halvesMinWidth = 600;

/// Whether a page of [size] is too low for one column and wide enough for two halves, as a phone
/// sideways is.
bool isLowAndWide(Size size) => size.height < _lowHeight && size.width >= _halvesMinWidth;

/// A page of voices: a title, the sample, the voices, and below them the [footer]. In two halves
/// the voices stand at the right and all the rest at the left.
class VoicesLayout extends StatelessWidget {
  const VoicesLayout({
    required this.title,
    required this.titleStyle,
    required this.selected,
    required this.onSelected,
    required this.footer,
    this.halves,
    super.key,
  });

  final String title;
  final TextStyle titleStyle;

  /// The chosen voice.
  final int selected;

  final ValueChanged<int> onSelected;
  final Widget footer;

  /// The width of the left half and of the gap beside it; `null` for one column.
  final ({double left, double gap})? halves;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      final list = VoiceList(selected: selected, onSelected: onSelected);
      if (halves case (:final left, :final gap)) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: left,
              child: _LeftHalf(
                header: _Header(
                  title: title,
                  titleStyle: titleStyle,
                  selected: selected,
                  // A low window has no room for the large sentence.
                  sampleSize: height < _lowHeight ? 21 : 30,
                  spacing: 24,
                ),
                footer: footer,
              ),
            ),
            SizedBox(width: gap),
            Expanded(
              child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: list),
            ),
          ],
        );
      }
      final header = _Centered(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: _Header(
          title: title,
          titleStyle: titleStyle,
          selected: selected,
          sampleSize: 21,
          spacing: 16,
        ),
      );
      final centeredList = _Centered(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
        child: list,
      );
      final pinned = height >= _pinnedMinHeight * MediaQuery.textScalerOf(context).scale(1);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (pinned) header,
          Expanded(
            child: SingleChildScrollView(
              child: pinned
                  ? centeredList
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[header, centeredList],
                    ),
            ),
          ),
          // Large text in a small window: the footer leaves half to the voices, and scrolls.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height / 2),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surface,
                border: Border(top: BorderSide(color: context.colors.line)),
              ),
              child: SingleChildScrollView(
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 14),
                  child: _Centered(
                    padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                    child: footer,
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

/// [child] in the middle of a window wider than it needs.
class _Centered extends StatelessWidget {
  const _Centered({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Padding(
        padding: padding,
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// The title, what the sample says, and its language.
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.titleStyle,
    required this.selected,
    required this.sampleSize,
    required this.spacing,
  });

  final String title;
  final TextStyle titleStyle;
  final int selected;
  final double sampleSize;
  final double spacing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: spacing,
    children: <Widget>[
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: Semantics(header: true, child: Text(title, style: titleStyle)),
        ),
      ),
      VoiceSampleSentence(selected: selected, fontSize: sampleSize),
      const VoiceSampleLanguage(),
    ],
  );
}

/// Everything but the voices, the footer at the bottom. It scrolls when the window is too low.
class _LeftHalf extends StatelessWidget {
  const _LeftHalf({required this.header, required this.footer});

  final Widget header;
  final Widget footer;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: <Widget>[
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 12, 40, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              header,
              const Spacer(),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.line)),
                ),
                child: Padding(padding: const EdgeInsets.only(top: 16), child: footer),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
