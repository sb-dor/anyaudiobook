import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColors, AppColorsContext;

/// A list at least this wide, for text of the usual size, has two columns.
const double _twoColumnsMinWidth = 560;

const double _gap = 8;

/// The voices to hear and to choose from, all of them at their full height: what is around it
/// scrolls. It needs a `VoiceSampleConfigWidget` above it, which plays the samples.
class VoiceList extends StatelessWidget {
  const VoiceList({required this.selected, required this.onSelected, this.defaultVoice, super.key});

  /// The chosen voice, an index into [voices].
  final int selected;

  final ValueChanged<int> onSelected;

  /// The voice to call the default, where another may be chosen.
  final int? defaultVoice;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final columns = constraints.maxWidth >= _twoColumnsMinWidth * scale ? 2 : 1;
      return Column(
        spacing: _gap,
        children: <Widget>[
          for (var first = 0; first < voices.length; first += columns)
            Row(
              spacing: _gap,
              children: <Widget>[
                for (final voice in voices.skip(first).take(columns))
                  Expanded(
                    child: _VoiceRow(
                      voice: voice,
                      selected: voice.index == selected,
                      isDefault: voice.index == defaultVoice,
                      onSelected: () => onSelected(voice.index),
                    ),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

/// A voice: the button that plays its sample, and the rest, which chooses it.
class _VoiceRow extends StatelessWidget {
  const _VoiceRow({
    required this.voice,
    required this.selected,
    required this.isDefault,
    required this.onSelected,
  });

  final Voice voice;
  final bool selected;
  final bool isDefault;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? colors.ink : colors.line, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        // Within the border.
        padding: const EdgeInsets.all(8),
        child: Row(
          spacing: 4,
          children: <Widget>[
            _SampleButton(voice: voice.index, name: voice.name(localization)),
            Expanded(
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  selected: selected,
                  inMutuallyExclusiveGroup: true,
                  child: InkWell(
                    onTap: onSelected,
                    borderRadius: BorderRadius.circular(10),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          spacing: 8,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  // One word, which shrinks as the notes under it.
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      voice.name(localization),
                                      style: const TextStyle(
                                        fontSize: 17,
                                        height: 1.4,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    children: <Widget>[
                                      _Note(
                                        voice.female
                                            ? localization.voiceFemale
                                            : localization.voiceMale,
                                      ),
                                      if (isDefault) _Note(localization.voiceDefault),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (selected) Icon(Icons.check_rounded, size: 24, color: colors.ink),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What is said of a voice under its name. Beside a fold in a small window large text shrinks to the
/// width instead of breaking a word.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: TextStyle(fontSize: 13, color: context.colors.muted)),
  );
}

/// Plays the sample of a voice, and stops it.
class _SampleButton extends StatelessWidget {
  const _SampleButton({required this.voice, required this.name});

  final int voice;
  final String name;

  @override
  Widget build(BuildContext context) => BlocSelector<VoiceSampleBloc, VoiceSampleState, bool>(
    selector: (state) => state.data.playing == voice,
    builder: (context, playing) {
      final localization = Localization.of(context);
      final colors = context.colors;
      return IconButton(
        onPressed: () => context.read<VoiceSampleBloc>().add(
          playing ? const VoiceSampleEvent.stop() : VoiceSampleEvent.play(voice),
        ),
        tooltip: playing ? localization.voiceStop(name) : localization.voiceHear(name),
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          visualDensity: VisualDensity.standard,
          backgroundColor: playing ? colors.voice : colors.background,
          // Ink of the day on the yellow, which is light in both themes.
          foregroundColor: playing ? AppColors.light.ink : colors.ink,
        ),
        icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 24),
      );
    },
  );
}
