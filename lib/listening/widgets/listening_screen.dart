import 'dart:math' as math;

import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/chapter_time_bar.dart';
import 'package:anyaudiobook/listening/widgets/listening_bottom_panel.dart';
import 'package:anyaudiobook/listening/widgets/listening_right_strip.dart';
import 'package:anyaudiobook/listening/widgets/listening_surface.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/reading_look_sheet.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, UiButton;

/// A strip this high holds the five buttons one above another, and the text has room for the rest
/// under it. In a lower one the tools stand beside the buttons.
const double _tallStrip = 480;

/// Windows with less height, or width, save on the space around things.
const double _roomyHeight = 700;
const double _wide = 600;

/// The player: the text of the book, which follows the voice, and the buttons, at the bottom or in a
/// strip at the right edge.
class ListeningScreen extends StatelessWidget {
  const ListeningScreen({
    required this.bloc,
    required this.bookId,
    required this.failed,
    required this.onTryAgain,
    super.key,
  });

  final ListeningBloc bloc;
  final int bookId;

  /// Whether the book could not be opened.
  final bool failed;

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final controls = context.listeningLayout.controls;
    return Scaffold(
      // On one side of a fold that separates the screen.
      body: DisplayFeatureSubScreen(
        child: LayoutBuilder(
          builder: (context, constraints) => BlocSelector<ListeningBloc, ListeningState, bool>(
            bloc: bloc,
            selector: (state) => state.data.hasVoices,
            builder: (context, hasVoices) {
              final Size(:width, :height) = constraints.biggest;
              final place = hasVoices ? controls : ControlsPlace.bottom;
              final look = _Look(
                roomy: height >= _roomyHeight,
                wide: width >= _wide && height >= _roomyHeight,
                strip: switch (place) {
                  ControlsPlace.bottom => _Strip.none,
                  ControlsPlace.rightEdge when height >= _tallStrip => _Strip.tall,
                  ControlsPlace.rightEdge => _Strip.low,
                },
              );
              // One Flex for every place of the buttons: the text keeps its state when they move.
              return Flex(
                direction: look.strip == _Strip.none ? Axis.vertical : Axis.horizontal,
                textDirection: TextDirection.ltr,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: SafeArea(
                      right: look.strip == _Strip.none,
                      bottom: look.strip != _Strip.none,
                      child: _Reading(
                        bloc: bloc,
                        bookId: bookId,
                        look: look,
                        failed: failed,
                        onTryAgain: onTryAgain,
                      ),
                    ),
                  ),
                  if (!hasVoices)
                    _DownloadPanel(maxHeight: height * .5)
                  else if (look.strip == _Strip.none)
                    ListeningBottomPanel(roomy: look.roomy, wide: look.wide)
                  else
                    ListeningRightStrip(low: look.strip == _Strip.low),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

enum _Strip { none, tall, low }

/// How the page uses the room it has.
@immutable
final class _Look {
  const _Look({required this.roomy, required this.wide, required this.strip});

  final bool roomy;
  final bool wide;
  final _Strip strip;

  EdgeInsets get header => switch (strip) {
    _Strip.tall => const EdgeInsets.fromLTRB(8, 12, 8, 4),
    _Strip.low => const EdgeInsets.fromLTRB(8, 6, 8, 0),
    _Strip.none when wide => const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    _Strip.none when roomy => const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    _Strip.none => const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
  };

  EdgeInsets get text => switch (strip) {
    _Strip.tall => const EdgeInsets.fromLTRB(24, 14, 24, 32),
    _Strip.low => const EdgeInsets.fromLTRB(24, 8, 24, 24),
    _Strip.none when wide => const EdgeInsets.fromLTRB(40, 32, 40, 60),
    _Strip.none when roomy => const EdgeInsets.fromLTRB(24, 20, 24, 40),
    _Strip.none => const EdgeInsets.fromLTRB(20, 12, 20, 24),
  };
}

/// The title, the text, and what is under it where the buttons stand beside it.
class _Reading extends StatelessWidget {
  const _Reading({
    required this.bloc,
    required this.bookId,
    required this.look,
    required this.failed,
    required this.onTryAgain,
  });

  final ListeningBloc bloc;
  final int bookId;
  final _Look look;
  final bool failed;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) => BlocSelector<ListeningBloc, ListeningState, ListeningBook?>(
    bloc: bloc,
    // The book before may still be open for a moment.
    selector: (state) => state.data.book?.id == bookId ? state.data.book : null,
    builder: (context, book) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: look.header,
          child: _Header(bloc: bloc, book: book),
        ),
        Expanded(
          child: switch (book) {
            null when failed => _NotOpened(onTryAgain: onTryAgain),
            null => const SizedBox.shrink(),
            _ when book.sentences.isEmpty => const SizedBox.shrink(),
            _ => _Text(bloc: bloc, book: book, padding: look.text),
          },
        ),
        _VoiceFailure(bloc: bloc),
        if (look.strip == _Strip.tall)
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: <Widget>[
                ChapterTimeBar(),
                ListeningTools(direction: Axis.horizontal),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The text of [book], in the size of the settings.
class _Text extends StatelessWidget {
  const _Text({required this.bloc, required this.book, required this.padding});

  final ListeningBloc bloc;
  final ListeningBook book;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => BlocSelector<SettingsBloc, SettingsState, int>(
    bloc: DependenciesScope.of(context).settingsBloc,
    selector: (state) => state.data.readingSize,
    builder: (context, size) => BlocSelector<ListeningBloc, ListeningState, int>(
      bloc: bloc,
      selector: (state) => state.data.sentence,
      builder: (context, sentence) => BookTextView(
        book: book,
        sentence: sentence,
        noted: const <int>{},
        textSize: AppSettings.readingSizes[size],
        padding: padding,
        onSentenceTap: (sentence) => bloc.add(ListeningEvent.jumpTo(sentence)),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.bloc, required this.book});

  final ListeningBloc bloc;
  final ListeningBook? book;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    return Row(
      spacing: 4,
      children: <Widget>[
        UiButton.icon(
          icon: Icons.arrow_back,
          label: localization.backButton,
          onPressed: () => AppNavigator.pop(context),
        ),
        Expanded(
          child: switch (book) {
            null => const SizedBox.shrink(),
            final book => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  // The only thing here that changes as the voice goes on.
                  BlocSelector<ListeningBloc, ListeningState, int>(
                    bloc: bloc,
                    selector: (state) => book.chapterOf(state.data.sentence),
                    builder: (context, chapter) => Text(
                      localization.libraryChapterOf(chapter + 1, book.chapters.length),
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ),
                ],
              ),
            ),
          },
        ),
        const _LookButton(),
      ],
    );
  }
}

/// "Aa".
class _LookButton extends StatelessWidget {
  const _LookButton();

  @override
  Widget build(BuildContext context) {
    void open() => showReadingLookSheet(context);
    return Semantics(
      container: true,
      button: true,
      label: Localization.of(context).listeningLook,
      onTap: open,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: open,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Text(
                'Aa',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: AppFonts.reading,
                  package: AppFonts.package,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontVariations: const <FontVariation>[FontVariation('opsz', 20)],
                  color: context.colors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotOpened extends StatelessWidget {
  const _NotOpened({required this.onTryAgain});

  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 16,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              child: Text(
                localization.somethingWentWrong,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: context.colors.muted),
              ),
            ),
            UiButton.secondary(label: localization.tryAgainButton, onPressed: onTryAgain),
          ],
        ),
      ),
    );
  }
}

/// Says why the voice has stopped by itself.
class _VoiceFailure extends StatelessWidget {
  const _VoiceFailure({required this.bloc});

  final ListeningBloc bloc;

  @override
  Widget build(BuildContext context) => BlocSelector<ListeningBloc, ListeningState, bool>(
    bloc: bloc,
    selector: (state) => state.data.status == NarrationStatus.failed,
    builder: (context, failed) => failed
        ? Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                Localization.of(context).listeningFailed,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}

/// The download of the voices, in place of the buttons, which would do nothing.
class _DownloadPanel extends StatelessWidget {
  const _DownloadPanel({required this.maxHeight});

  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    return ListeningSurface(
      border: Border(top: BorderSide(color: context.colors.line)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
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
              child: const VoiceDownloadStatus(),
            ),
          ),
        ),
      ),
    );
  }
}
