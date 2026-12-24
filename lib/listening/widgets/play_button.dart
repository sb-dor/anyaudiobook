import 'dart:async';

import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/player_icon.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext;

/// How long the voice may take to begin before the button shows that it is waited for.
const Duration _patience = Duration(milliseconds: 300);

/// The same after a jump, which the narrator follows with 0.3 s of quiet in case another one comes.
const Duration _patienceAfterJump = Duration(milliseconds: 600);

/// The yellow button that starts and pauses the voice, with a ring while the voice is waited for.
class PlayButton extends StatelessWidget {
  const PlayButton({required this.bloc, required this.size, super.key});

  final ListeningBloc bloc;

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<
        ListeningBloc,
        ListeningState,
        ({bool enabled, bool canPause, bool waits, int sentence})
      >(
        bloc: bloc,
        selector: (state) => (
          enabled: state.data.book != null && state.data.hasVoices,
          canPause: state.data.canPause,
          waits: state.data.status == NarrationStatus.preparing,
          sentence: state.data.sentence,
        ),
        builder: (context, now) {
          final localization = Localization.of(context);
          final label = now.canPause ? localization.listeningPause : localization.listeningPlay;
          // Ink on the yellow of the voice, which is light at night too.
          final ink = AppColors.light.ink;
          final onPressed = now.enabled
              ? () => bloc.add(
                  now.canPause ? const ListeningEvent.pause() : const ListeningEvent.play(),
                )
              : null;
          return Semantics(
            container: true,
            button: true,
            enabled: now.enabled,
            label: label,
            onTap: onPressed,
            excludeSemantics: true,
            child: Opacity(
              opacity: now.enabled ? 1 : .4,
              child: SizedBox.square(
                dimension: size,
                child: Material(
                  color: context.colors.voice,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPressed,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        PlayerIcon(
                          now.canPause ? PlayerIcons.pause : PlayerIcons.play,
                          size: size * (now.canPause ? .47 : .5),
                          strokeWidth: 3.4,
                          color: ink,
                        ),
                        _WaitRing(
                          waits: now.waits,
                          sentence: now.sentence,
                          size: size - 8,
                          color: ink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
}

/// Turns once the voice is waited for longer than [_patience]. Every jump begins the wait anew, with
/// [_patienceAfterJump], so that no ring flashes at ten quick taps.
class _WaitRing extends StatefulWidget {
  const _WaitRing({
    required this.waits,
    required this.sentence,
    required this.size,
    required this.color,
  });

  final bool waits;
  final int sentence;
  final double size;
  final Color color;

  @override
  State<_WaitRing> createState() => _WaitRingState();
}

class _WaitRingState extends State<_WaitRing> {
  Timer? _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    if (widget.waits) _wait(_patience);
  }

  @override
  void didUpdateWidget(_WaitRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.waits) {
      _timer?.cancel();
      _shown = false;
    } else if (widget.sentence != oldWidget.sentence) {
      if (!_shown) _wait(_patienceAfterJump);
    } else if (!oldWidget.waits) {
      _wait(_patience);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait(Duration time) {
    _timer?.cancel();
    _timer = Timer(time, () => setState(() => _shown = true));
  }

  @override
  Widget build(BuildContext context) => _shown
      ? RepaintBoundary(
          child: SizedBox.square(
            dimension: widget.size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: widget.color,
              backgroundColor: Colors.transparent,
            ),
          ),
        )
      : const SizedBox.shrink();
}
