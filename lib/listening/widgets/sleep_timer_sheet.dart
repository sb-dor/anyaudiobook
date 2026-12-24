import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/listening/widgets/listening_sheet.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

const List<SleepTimer> _timers = <SleepTimer>[
  SleepAfter(Duration(minutes: 15)),
  SleepAfter(Duration(minutes: 30)),
  SleepAfter(Duration(hours: 1)),
  SleepAtChapterEnd(),
];

/// The timer in words.
extension SleepTimerName on SleepTimer {
  String name(GeneratedLocalization localization) => switch (this) {
    SleepAfter(:final duration) when duration.inMinutes == 60 => localization.sleepHour,
    SleepAfter(:final duration) => localization.sleepMinutes(duration.inMinutes),
    SleepAtChapterEnd() => localization.sleepChapter,
  };
}

/// Asks when the voice is to stop by itself.
Future<void> showSleepTimerSheet(BuildContext context) =>
    showListeningSheet<void>(context, builder: (context) => const _SleepTimerSheet());

class _SleepTimerSheet extends StatelessWidget {
  const _SleepTimerSheet();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).listeningBloc;
    void choose(SleepTimer? timer) {
      bloc.add(ListeningEvent.sleepTimerSet(timer));
      Navigator.pop(context);
    }

    return ListeningSheet(
      title: localization.sleepTitle,
      child: BlocSelector<ListeningBloc, ListeningState, SleepTimer?>(
        bloc: bloc,
        selector: (state) => state.data.sleepTimer,
        builder: (context, chosen) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 4,
            children: <Widget>[
              for (final timer in _timers)
                _Option(
                  label: timer.name(localization),
                  selected: timer == chosen,
                  onTap: () => choose(timer),
                ),
              if (chosen != null)
                _Option(label: localization.sleepOff, selected: false, onTap: () => choose(null)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  localization.sleepNote,
                  style: TextStyle(fontSize: 14, height: 1.45, color: context.colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A time to stop at; the chosen one is yellow, as it is the voice's.
class _Option extends StatelessWidget {
  const _Option({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = selected ? colors.spokenInk : colors.ink;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.spokenBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  spacing: 12,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          color: ink,
                        ),
                      ),
                    ),
                    if (selected)
                      PlayerIcon(PlayerIcons.check, size: 22, strokeWidth: 2.6, color: ink),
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
