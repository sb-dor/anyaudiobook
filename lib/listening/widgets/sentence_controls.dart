import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext;

/// How large the buttons are, by the room there is.
enum ControlsSize {
  /// For windows with little room.
  compact,
  usual,

  /// For tablets, and for the lower half of a folded phone.
  large,

  /// For the lower half of a folded tablet.
  huge,
}

typedef _Sizes = ({double height, double icon, double play});

/// Play and Pause between the buttons that move by sentence and by paragraph: a row over the width
/// it gets, or a column.
class SentenceControls extends StatelessWidget {
  const SentenceControls({required this.direction, this.size = ControlsSize.usual, super.key});

  final Axis direction;

  final ControlsSize size;

  _Sizes get _sizes => switch ((size, direction)) {
    (ControlsSize.huge, _) => (height: 87, icon: 41, play: 110),
    (ControlsSize.large, _) => (height: 69, icon: 31, play: 85),
    (ControlsSize.usual, Axis.horizontal) => (height: 62, icon: 28, play: 76),
    (ControlsSize.compact, Axis.vertical) => (height: 54, icon: 24, play: 65),
    _ => (height: 58, icon: 26, play: 70),
  };

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).listeningBloc;
    final sizes = _sizes;
    final children = <Widget>[
      _StepButton(
        bloc: bloc,
        icon: PlayerIcons.previousParagraph,
        label: localization.listeningParagraph,
        name: localization.listeningPreviousParagraph,
        event: const ListeningEvent.previousParagraph(),
        direction: direction,
        sizes: sizes,
      ),
      _StepButton(
        bloc: bloc,
        icon: PlayerIcons.previousSentence,
        label: localization.listeningSentence,
        name: localization.listeningPreviousSentence,
        event: const ListeningEvent.previousSentence(),
        direction: direction,
        sizes: sizes,
      ),
      PlayButton(bloc: bloc, size: sizes.play),
      _StepButton(
        bloc: bloc,
        icon: PlayerIcons.nextSentence,
        label: localization.listeningSentence,
        name: localization.listeningNextSentence,
        event: const ListeningEvent.nextSentence(),
        direction: direction,
        sizes: sizes,
      ),
      _StepButton(
        bloc: bloc,
        icon: PlayerIcons.nextParagraph,
        label: localization.listeningParagraph,
        name: localization.listeningNextParagraph,
        event: const ListeningEvent.nextParagraph(),
        direction: direction,
        sizes: sizes,
      ),
    ];
    return switch (direction) {
      Axis.vertical => Column(mainAxisSize: MainAxisSize.min, spacing: 2, children: children),
      // Back is at the left in every language, as the arrows are.
      Axis.horizontal => Row(
        textDirection: TextDirection.ltr,
        spacing: 6,
        children: <Widget>[
          for (final child in children)
            if (child is PlayButton) child else Expanded(child: child),
        ],
      ),
    };
  }
}

/// Moves the voice; see [event].
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.bloc,
    required this.icon,
    required this.label,
    required this.name,
    required this.event,
    required this.direction,
    required this.sizes,
  });

  final ListeningBloc bloc;
  final PlayerIcons icon;

  /// The word under the icon.
  final String label;

  /// What a screen reader says.
  final String name;

  final ListeningEvent event;
  final Axis direction;
  final _Sizes sizes;

  @override
  Widget build(BuildContext context) => BlocSelector<ListeningBloc, ListeningState, bool>(
    bloc: bloc,
    selector: (state) => state.data.book != null,
    builder: (context, enabled) {
      final onPressed = enabled ? () => bloc.add(event) : null;
      final colors = context.colors;
      return Semantics(
        container: true,
        button: true,
        enabled: enabled,
        label: name,
        onTap: onPressed,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: direction == Axis.vertical ? 76 : null,
              height: sizes.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 5,
                children: <Widget>[
                  PlayerIcon(
                    icon,
                    size: sizes.icon,
                    strokeWidth: 2.2,
                    color: enabled ? colors.ink : colors.muted,
                    quarterTurns: direction == Axis.vertical ? 1 : 0,
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1,
                          fontWeight: FontWeight.w500,
                          color: colors.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
