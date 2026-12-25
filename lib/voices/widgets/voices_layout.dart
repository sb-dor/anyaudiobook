import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/above_fold.dart';
import 'package:anyaudiobook/_core/widget/beside_fold.dart';
import 'package:anyaudiobook/_core/widget/message_bar.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The widest the page is drawn where all of it stands in one column.
const double _maxWidth = 952;

/// From this height on, for text of the usual size, the title and the sample stay in sight while
/// the voices scroll below them.
const double _pinnedMinHeight = 640;

/// A lower page has no room for the voices below the rest: they stand beside it, where [fitsHalf]
/// finds the halves wide enough.
const double _lowHeight = 480;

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
    this.leftHalf,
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

  /// The width of the left half, where the window asks for halves. They meet at the [fold], if there
  /// is one.
  final double? leftHalf;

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

  /// The width of the left half of a low page, where both are wide enough for the text.
  double? _lowHalf(BuildContext context, BoxConstraints constraints) {
    final half = constraints.maxWidth / 2;
    return constraints.maxHeight < _lowHeight && fitsHalf(half, MediaQuery.textScalerOf(context))
        ? half
        : null;
  }

  /// The [insets] are those the page keeps clear of.
  Widget _build(BuildContext context, BoxConstraints constraints, EdgeInsets insets) {
    final height = constraints.maxHeight;
    final gap = fold?.width ?? 0;
    if (leftHalf case final double left when fold != null) {
      final scaler = MediaQuery.textScalerOf(context);
      if (!fitsHalf(left, scaler) || !fitsHalf(constraints.maxWidth - left - gap, scaler)) {
        // A small window has no room for the two parts beside the fold: one side has all.
        return BesideFold.builder(
          leftWidth: left,
          builder: (context, side) => LayoutBuilder(
            builder: (context, constraints) => _buildOneColumn(
              context,
              constraints,
              side == FoldSide.left
                  ? EdgeInsets.only(left: insets.left)
                  : EdgeInsets.only(right: insets.right),
            ),
          ),
        );
      }
    }
    if (leftHalf ?? _lowHalf(context, constraints) case final double left) {
      final inset = MediaQuery.paddingOf(context).bottom;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: left,
            child: PageHalf(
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
          ),
          SizedBox(width: gap),
          Expanded(
            child: PageHalf(
              child: _VoicesScroll(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + inset),
                voices: _voices,
                end: listEndBuilder(context, false),
              ),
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

  Widget get _voices => VoiceList(selected: selected, onSelected: onSelected);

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
    // In a narrow page the title and the sample take so many lines that they leave no room.
    final pinned =
        height >= _pinnedMinHeight * textScale &&
        fitsHalf(constraints.maxWidth, MediaQuery.textScalerOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (pinned) header,
        Expanded(
          child: _VoicesScroll(
            header: pinned ? null : header,
            // Where a footer stands below, it keeps clear of the system's bar.
            padding: EdgeInsets.fromLTRB(
              24,
              4,
              24,
              20 + (footer == _Footer.scrolling ? MediaQuery.paddingOf(context).bottom : 0),
            ),
            voices: _voices,
            end: listEndBuilder(context, footer == _Footer.short),
            footer: footer == _Footer.scrolling ? footerBuilder(context, true) : null,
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

/// The voices as they scroll, with the [header] above them where it is not pinned. The voice at the
/// top stays there when a fold begins or ends and the page takes another form.
class _VoicesScroll extends StatefulWidget {
  const _VoicesScroll({
    required this.padding,
    required this.voices,
    required this.end,
    this.header,
    this.footer,
  });

  final Widget? header;
  final EdgeInsets padding;
  final Widget voices;

  /// Stands under the last voice.
  final Widget? end;

  /// Stands under the [end].
  final Widget? footer;

  @override
  State<_VoicesScroll> createState() => _VoicesScrollState();
}

class _VoicesScrollState extends State<_VoicesScroll> {
  /// The rows of the voices in two columns.
  static final int _pairs = (voices.length / 2).ceil();

  /// How far the voices are scrolled, as a share of the height of them all, and that height: another
  /// form has another header, and may have another number of columns.
  static const ValueKey<String> _place = ValueKey<String>('voices place');

  final ScrollController _controller = ScrollController();
  final GlobalKey _voices = GlobalKey();
  bool _returns = false;

  /// Where the voices begin in the content, and their height.
  (double, double)? get _extent {
    final box = _voices.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return (RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset, box.size.height);
  }

  @override
  void initState() {
    super.initState();
    if (PageStorage.maybeOf(context)?.readState(context, identifier: _place) case (
      final double at,
      final double height,
    )) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _return(at, height));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _return(double at, double heightThen) {
    if (!mounted || !_controller.hasClients) return;
    if (_extent case (final start, final height)) {
      // With another number of columns the voices that were at the top may share a row: it is shown
      // whole.
      final place = height == heightThen ? at : (at * _pairs).floor() / _pairs;
      _returns = true;
      _controller.jumpTo(math.min(start + place * height, _controller.position.maxScrollExtent));
      _returns = false;
    }
  }

  bool _onScroll(ScrollUpdateNotification notification) {
    // A form with less to scroll may not come as far: the place is that of the listener.
    if (_returns) return false;
    if (_extent case (final start, final height)) {
      final at = (notification.metrics.pixels - start) / height;
      PageStorage.maybeOf(context)
          ?.writeState(context, at > 0 ? (at, height) : null, identifier: _place);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollUpdateNotification>(
    onNotification: _onScroll,
    child: SingleChildScrollView(
      controller: _controller,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ?widget.header,
          _Centered(
            padding: widget.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                KeyedSubtree(key: _voices, child: widget.voices),
                if (widget.end case final Widget end) ...<Widget>[const SizedBox(height: 12), end],
                if (widget.footer case final Widget footer) ...<Widget>[
                  const SizedBox(height: 20),
                  footer,
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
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
