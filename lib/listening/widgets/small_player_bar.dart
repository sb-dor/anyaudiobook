import 'dart:math' as math;

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// Around the words, and the two lines of words of the usual size.
const double _verticalPadding = 8;
const double _minHeight = 48;
const double _linesHeight = 42;

/// The [book] that is open, under a tab: its button plays and pauses, its words open the player.
class SmallPlayerBar extends StatelessWidget {
  const SmallPlayerBar({required this.bloc, required this.book, required this.reads, super.key});

  final ListeningBloc bloc;
  final ListeningBook book;

  /// Whether the voice reads it now.
  final bool reads;

  /// How high it is at most, for who has to find a place for it.
  static double heightOf(BuildContext context) =>
      2 * _verticalPadding +
      math.max(_minHeight, _linesHeight * MediaQuery.textScalerOf(context).scale(1));

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    // The colours of the page, the other way round.
    final colors = context.colors;
    return Material(
      color: colors.ink,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: <Widget>[
          Expanded(
            child: MergeSemantics(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => AppNavigator.rootOf(context)?.show(ListeningPage(book.id)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, _verticalPadding, 12, _verticalPadding),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: _minHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: colors.surface,
                            ),
                          ),
                          Text(
                            reads
                                ? localization.listeningIsReading(
                                    voices[book.voice].name(localization),
                                  )
                                : localization.listeningOnPause,
                            style: TextStyle(fontSize: 13, color: colors.line),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PlayButton(bloc: bloc, size: 48),
          ),
        ],
      ),
    );
  }
}
