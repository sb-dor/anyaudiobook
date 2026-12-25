import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/above_fold.dart';
import 'package:anyaudiobook/_core/widget/message_bar.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The widest the page is drawn where all of it stands in one column.
const double _maxWidth = 952;

/// From this height on, for text of the usual size, the title and the sample stay in sight while
/// the voices scroll below them.
const double _pinnedMinHeight = 640;

/// A lower page has no room for the voices below the rest: they stand beside it, where each half has
/// [_halfMinWidth] and [_halfMinTextWidth] more for text of the usual size. That is what the row of
/// the chosen voice and the switch of the languages need for their longest Russian words.
const double _lowHeight = 480;
const double _halfMinWidth = 150;
const double _halfMinTextWidth = 120;

/// A page lower than this, and by [_shortMinTextHeight] more for text of the usual size, has no voice
/// in sight above the whole footer. It keeps the button only, what goes with the button stands under
/// the voices, and above them everything takes less room.
const double _shortMinHeight = 160;
const double _shortMinTextHeight = 320;

/// From this width of the page on, for text of the usual size, the sample and the switch of the
/// languages stand side by side where height is short.
const double _sideBySideMinWidth = 360;

/// Builds a part of the page; `hasTerms` tells it to have the terms of the voices with it.
// ignore: avoid_positional_boolean_parameters
typedef VoicesPartBuilder = Widget? Function(BuildContext context, bool hasTerms);

/// A page of voices: a title, the sample, the voices, and below them the footer. In two halves
/// the voices stand at the right and all the rest at the left; a low and wide page has them too.
/// Over a fold that runs across the footer stands below it, and all the rest above.
///
/// It fills the page and keeps clear of the system's insets.
class VoicesLayout extends StatelessWidget {
  const VoicesLayout({
    required this.title,
    required this.titleStyle,
    required this.selected,
    required this.onSelected,
    required this.footerBuilder,
    required this.listEndBuilder,
    this.fold,
    this.halves,
    super.key,
  });

  final String title;
  final TextStyle titleStyle;

  /// The chosen voice.
  final int selected;

  final ValueChanged<int> onSelected;

  /// What can be done with the voices. It has the terms with it where there is room for them.
  final VoicesPartBuilder footerBuilder;

  /// Stands under the last voice. It has the terms where the footer has not.
  final VoicesPartBuilder listEndBuilder;

  /// The fold that counts, if there is one.
  final Rect? fold;

  /// The width of the left half and of the gap beside it, where the window asks for halves.
  final ({double left, double gap})? halves;

  @override
  Widget build(BuildContext context) => BlocListener<VoiceSampleBloc, VoiceSampleState>(
    listenWhen: (_, state) => state is VoiceSample$ErrorState,
    listener: (context, _) => showMessage(context, Localization.of(context).voiceSampleFailed),
    child: switch (fold) {
      final Rect fold when fold.width > fold.height => AboveFold(
        fold: fold,
        actions: footerBuilder(context, true) ?? const SizedBox.shrink(),
        contentBuilder: (context, hasFooter) => LayoutBuilder(
          builder: (context, constraints) => _buildColumn(
            context,
            constraints,
            footer: hasFooter ? _Footer.scrolling : _Footer.none,
          ),
        ),
      ),
      _ => SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (_, constraints) => _build(context, constraints, MediaQuery.paddingOf(context)),
        ),
      ),
    },
  );

  /// The halves of a low page, where they are wide enough for the text.
  ({double left, double gap})? _lowHalves(BuildContext context, BoxConstraints constraints) {
    final half = constraints.maxWidth / 2;
    final needed = _halfMinWidth + _halfMinTextWidth * MediaQuery.textScalerOf(context).scale(1);
    return constraints.maxHeight < _lowHeight && half >= needed ? (left: half, gap: 0) : null;
  }

  /// The [insets] are those the page keeps clear of.
  Widget _build(BuildContext context, BoxConstraints constraints, EdgeInsets insets) {
    final height = constraints.maxHeight;
    if (halves case (:final left, :final gap) when fold != null) {
      final textScaler = MediaQuery.textScalerOf(context);
      final right = constraints.maxWidth - left - gap;
      if (!fitsBesideFold(left, textScaler) || !fitsBesideFold(right, textScaler)) {
        // A small window has no room for the two parts beside the fold: one side has all.
        final first = standsLeft(left: left, right: right, textScaler: textScaler);
        return Align(
          alignment: first ? Alignment.centerLeft : Alignment.centerRight,
          child: SizedBox(
            width: first ? left : right,
            child: LayoutBuilder(
              builder: (context, constraints) => _buildOneColumn(
                context,
                constraints,
                first ? EdgeInsets.only(left: insets.left) : EdgeInsets.only(right: insets.right),
              ),
            ),
          ),
        );
      }
    }
    if (halves ?? _lowHalves(context, constraints) case (:final left, :final gap)) {
      final inset = MediaQuery.paddingOf(context).bottom;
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
              footer: footerBuilder(context, true),
            ),
          ),
          SizedBox(width: gap),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + inset),
              child: _list(context, hasTerms: false),
            ),
          ),
        ],
      );
    }
    return _buildOneColumn(context, constraints, insets);
  }

  Widget _buildOneColumn(BuildContext context, BoxConstraints constraints, EdgeInsets insets) {
    final needed =
        _shortMinHeight + _shortMinTextHeight * MediaQuery.textScalerOf(context).scale(1);
    return _buildColumn(
      context,
      constraints,
      footer: constraints.maxHeight < needed ? _Footer.short : _Footer.whole,
      insets: insets,
    );
  }

  Widget _list(BuildContext context, {required bool hasTerms}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: <Widget>[
      VoiceList(selected: selected, onSelected: onSelected),
      ?listEndBuilder(context, hasTerms),
    ],
  );

  /// All of it one under another, with the [footer] at the bottom. Its ground reaches over the
  /// [insets] at the sides to the edges of the window.
  Widget _buildColumn(
    BuildContext context,
    BoxConstraints constraints, {
    required _Footer footer,
    EdgeInsets insets = EdgeInsets.zero,
  }) {
    final height = constraints.maxHeight;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final short = height < _shortMinHeight + _shortMinTextHeight * textScale;
    final header = _Centered(
      padding: short
          ? const EdgeInsets.fromLTRB(24, 12, 24, 8)
          : const EdgeInsets.fromLTRB(24, 12, 24, 16),
      child: _Header(
        title: title,
        titleStyle: short ? titleStyle.copyWith(fontSize: _shortTitleSize) : titleStyle,
        selected: selected,
        sampleSize: short ? 17 : 21,
        spacing: short ? 8 : 16,
        sideBySide: short && constraints.maxWidth >= _sideBySideMinWidth * textScale,
      ),
    );
    final list = _Centered(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _list(context, hasTerms: footer == _Footer.short),
          if (footer == _Footer.scrolling) ...<Widget>[
            const SizedBox(height: 20),
            ?footerBuilder(context, true),
          ],
        ],
      ),
    );
    final pinned = height >= _pinnedMinHeight * textScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (pinned) header,
        Expanded(
          child: SingleChildScrollView(
            child: pinned
                ? list
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[header, list],
                  ),
          ),
        ),
        if (footer == _Footer.whole || footer == _Footer.short)
          // Large text in a small window: the footer leaves half to the voices, and scrolls.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: height / 2),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  left: -insets.left,
                  top: 0,
                  right: -insets.right,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      border: Border(top: BorderSide(color: context.colors.line)),
                    ),
                  ),
                ),
                SingleChildScrollView(
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: 14),
                    child: _Centered(
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                      child: footerBuilder(context, footer == _Footer.whole),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The title of a page short of height.
const double _shortTitleSize = 24;

/// The footer of a page in one column.
enum _Footer {
  /// At the bottom, with the terms.
  whole,

  /// At the bottom, without them.
  short,

  /// Under the last voice, where nothing else has room.
  scrolling,

  /// Not here, but below a fold.
  none,
}

/// [child] in the middle of a window wider than it needs.
class _Centered extends StatelessWidget {
  const _Centered({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget? child;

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
    this.sideBySide = false,
  });

  final String title;
  final TextStyle titleStyle;
  final int selected;
  final double sampleSize;
  final double spacing;

  /// Whether the languages stand beside what the sample says.
  final bool sideBySide;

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
      if (sideBySide)
        Row(
          spacing: 16,
          children: <Widget>[
            Expanded(
              child: VoiceSampleSentence(selected: selected, fontSize: sampleSize),
            ),
            const VoiceSampleLanguage(),
          ],
        )
      else ...<Widget>[
        VoiceSampleSentence(selected: selected, fontSize: sampleSize),
        const VoiceSampleLanguage(),
      ],
    ],
  );
}

/// Everything but the voices, the footer at the bottom. It scrolls when the window is too low.
class _LeftHalf extends StatelessWidget {
  const _LeftHalf({required this.header, required this.footer});

  final Widget header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: <Widget>[
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(32, 12, 40, 28 + MediaQuery.paddingOf(context).bottom),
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
