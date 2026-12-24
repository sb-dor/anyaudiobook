import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/listening/widgets/sleep_timer_sheet.dart';
import 'package:anyaudiobook/listening/widgets/voice_sheet.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// The speed, the sleep timer and the voice, in a row over the width it gets or in a column.
class ListeningTools extends StatelessWidget {
  const ListeningTools({required this.direction, super.key});

  final Axis direction;

  @override
  Widget build(BuildContext context) {
    const children = <Widget>[_SpeedTool(), _TimerTool(), _VoiceTool()];
    return switch (direction) {
      Axis.vertical => const SizedBox(
        width: 76,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: children,
        ),
      ),
      Axis.horizontal => Row(
        children: <Widget>[for (final child in children) Expanded(child: child)],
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
