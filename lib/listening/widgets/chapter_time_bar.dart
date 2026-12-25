import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// A bar narrower than this many times the size of the text goes over the times, not between them.
const double _narrow = 14;
const double _textSize = 13;

/// How long the chapter has been read, and how long it goes on at this speed.
class ChapterTimeBar extends StatelessWidget {
  const ChapterTimeBar({super.key});

  /// The whole minutes behind and the started ones ahead, and the part that is behind.
  static ({int heard, int left, double part}) _timeOf(ListeningState state) {
    final ListeningData(:book, :sentence, :speed, :lettersPerSecond, :status) = state.data;
    if (book == null) return (heard: 0, left: 0, part: 0);
    var (:heard, :left) = book.chapterTime(
      sentence,
      speed: speed,
      lettersPerSecond: lettersPerSecond,
    );
    if (status == NarrationStatus.finished) (heard, left) = (heard + left, Duration.zero);
    final all = heard + left;
    return (
      heard: heard.inMinutes,
      left: (left.inMilliseconds / Duration.millisecondsPerMinute).ceil(),
      part: all == Duration.zero ? 0 : heard.inMicroseconds / all.inMicroseconds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    return MergeSemantics(
      child: DefaultTextStyle.merge(
        style: TextStyle(fontSize: _textSize, color: colors.muted),
        child: BlocSelector<ListeningBloc, ListeningState, ({int heard, int left, double part})>(
          bloc: DependenciesScope.of(context).listeningBloc,
          selector: _timeOf,
          builder: (context, time) {
            final heard = Text(localization.listeningMinutes(time.heard));
            final left = Text(localization.listeningMinutesLeft(time.left));
            final bar = ExcludeSemantics(
              child: LinearProgressIndicator(
                value: time.part,
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
            );
            return LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth < MediaQuery.textScalerOf(context).scale(_textSize) * _narrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: <Widget>[
                        bar,
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: <Widget>[heard, left],
                        ),
                      ],
                    )
                  : Row(
                      spacing: 12,
                      children: <Widget>[
                        heard,
                        Expanded(child: bar),
                        left,
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}
