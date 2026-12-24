import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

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
        style: TextStyle(fontSize: 13, color: colors.muted),
        child: BlocSelector<ListeningBloc, ListeningState, ({int heard, int left, double part})>(
          bloc: DependenciesScope.of(context).listeningBloc,
          selector: _timeOf,
          builder: (context, time) => Row(
            spacing: 12,
            children: <Widget>[
              Text(localization.listeningMinutes(time.heard)),
              Expanded(
                child: ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: time.part,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(localization.listeningMinutesLeft(time.left)),
            ],
          ),
        ),
      ),
    );
  }
}
