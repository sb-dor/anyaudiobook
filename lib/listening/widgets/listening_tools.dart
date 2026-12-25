import 'dart:async';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/listening/widgets/sleep_timer_sheet.dart';
import 'package:anyaudiobook/listening/widgets/voice_sheet.dart';
import 'package:anyaudiobook/saved_places/bloc/saved_places_bloc.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// Which of the tools stand together.
enum ToolsShown {
  all,

  /// How the book is read: the speed, the sleep timer and the voice.
  reading,

  /// What is marked in it.
  marks,
}

/// The least width of a tool.
const double _leastTool = 48;

/// The speed, the sleep timer, the voice and the saved place, in a row over the width it gets, in two
/// rows where that is too narrow, or in a column.
class ListeningTools extends StatelessWidget {
  const ListeningTools({required this.direction, this.shown = ToolsShown.all, super.key});

  final Axis direction;
  final ToolsShown shown;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (shown != ToolsShown.marks) ...const <Widget>[_SpeedTool(), _TimerTool(), _VoiceTool()],
      if (shown != ToolsShown.reading) const _PlaceTool(),
    ];
    return switch (direction) {
      Axis.vertical => SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: children,
        ),
      ),
      Axis.horizontal => LayoutBuilder(
        builder: (context, constraints) {
          final fits = constraints.maxWidth >= children.length * _leastTool;
          final first = fits ? children.length : (children.length + 1) ~/ 2;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final row in [children.take(first), children.skip(first)])
                if (row.isNotEmpty)
                  Row(children: <Widget>[for (final child in row) Expanded(child: child)]),
            ],
          );
        },
      ),
    };
  }
}

/// Goes to the next speed.
class _SpeedTool extends StatelessWidget {
  const _SpeedTool();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    // The speed is one of the settings, which tell the voice.
    final settings = DependenciesScope.of(context).settingsBloc;
    return BlocSelector<SettingsBloc, SettingsState, double>(
      bloc: settings,
      selector: (state) => state.data.speed,
      builder: (context, speed) {
        final value = localization.listeningSpeedValue(speed);
        return _Tool(
          label: localization.listeningSpeed,
          name: localization.listeningSpeedLabel,
          value: value,
          onPressed: () {
            const speeds = AppSettings.speeds;
            final next = speeds[(speeds.indexOf(speed) + 1) % speeds.length];
            settings.add(SettingsEvent.speedChanged(next));
          },
          child: Text(
            value,
            style: const TextStyle(fontSize: 17, height: 1, fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}

/// Opens the sleep timer; says for how long it is set.
class _TimerTool extends StatelessWidget {
  const _TimerTool();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).listeningBloc;
    return BlocSelector<ListeningBloc, ListeningState, SleepTimer?>(
      bloc: bloc,
      selector: (state) => state.data.sleepTimer,
      builder: (context, timer) => _Tool(
        label: switch (timer) {
          null => localization.listeningTimer,
          SleepAfter(:final duration) when duration.inMinutes == 60 => localization.sleepShortHour,
          SleepAfter(:final duration) => localization.listeningMinutes(duration.inMinutes),
          SleepAtChapterEnd() => localization.sleepShortChapter,
        },
        name: localization.listeningTimer,
        value: timer == null ? localization.sleepNotSet : timer.name(localization),
        onPressed: () => showSleepTimerSheet(context),
        child: const PlayerIcon(PlayerIcons.timer, size: 22),
      ),
    );
  }
}

/// Opens the voices; says which one reads.
class _VoiceTool extends StatelessWidget {
  const _VoiceTool();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).listeningBloc;
    return BlocSelector<ListeningBloc, ListeningState, int?>(
      bloc: bloc,
      selector: (state) => state.data.book?.voice,
      builder: (context, voice) {
        final name = voice == null ? null : voices[voice].name(localization);
        return _Tool(
          label: name ?? localization.bookVoice,
          name: localization.bookVoice,
          value: name,
          onPressed: voice == null ? null : () => showVoiceSheet(context),
          child: const PlayerIcon(PlayerIcons.voice, size: 22),
        );
      },
    );
  }
}

/// Marks the sentence that is read, or takes its mark away.
class _PlaceTool extends StatefulWidget {
  const _PlaceTool();

  @override
  State<_PlaceTool> createState() => _PlaceToolState();
}

class _PlaceToolState extends State<_PlaceTool> {
  /// The sentence that was read when the finger went down: the voice may go on before it is lifted.
  int? _touched;

  /// Changes the mark of [sentence], unless that is being done: the button does not show it yet.
  void _toggle(int sentence) {
    final places = context.read<SavedPlacesBloc>();
    if (places.state.data.changing.contains(sentence)) return;
    places.add(SavedPlacesEvent.toggle(sentence));
  }

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final listening = DependenciesScope.of(context).listeningBloc;
    final places = context.read<SavedPlacesBloc>();
    return BlocSelector<ListeningBloc, ListeningState, int?>(
      bloc: listening,
      // The book of another page may still be open for a moment.
      selector: (state) => state.data.book?.id == places.bookId ? state.data.sentence : null,
      builder: (context, sentence) => BlocSelector<SavedPlacesBloc, SavedPlacesState, bool?>(
        selector: (state) => sentence == null ? null : state.data.isSaved(sentence),
        builder: (context, isSaved) => Listener(
          onPointerDown: (_) => _touched = sentence,
          // After the tap, which comes with the same event: what is not a finger marks the present
          // sentence.
          onPointerUp: (_) => scheduleMicrotask(() => _touched = null),
          onPointerCancel: (_) => _touched = null,
          child: _Tool(
            label: isSaved ?? false ? localization.savedPlaceSaved : localization.savedPlaceSave,
            name: localization.savedPlaceLabel,
            value: switch (isSaved) {
              null => null,
              true => localization.savedPlaceSaved,
              false => localization.savedPlaceNotSaved,
            },
            onPressed: sentence == null || isSaved == null
                ? null
                : () => _toggle(_touched ?? sentence),
            child: PlayerIcon(
              isSaved ?? false ? PlayerIcons.placeSaved : PlayerIcons.place,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture, or a value, over a word.
class _Tool extends StatelessWidget {
  const _Tool({
    required this.label,
    required this.name,
    required this.value,
    required this.onPressed,
    required this.child,
  });

  /// The word on the screen.
  final String label;

  /// What a screen reader says, and then [value].
  final String name;

  final String? value;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ink = context.colors.ink;
    return Semantics(
      container: true,
      button: true,
      enabled: onPressed != null,
      label: name,
      value: value,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 60, minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: IconTheme(
                data: IconThemeData(color: ink),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: <Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 22),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: FittedBox(fit: BoxFit.scaleDown, child: child),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
