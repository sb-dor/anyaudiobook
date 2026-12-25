import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, AppFonts, SegmentedSwitch;

const double _lineHeight = 1.5;

/// What the sample says, marked while it is heard: that of the voice that plays, or in silence
/// that of the [selected] one.
class VoiceSampleSentence extends StatelessWidget {
  const VoiceSampleSentence({required this.selected, required this.fontSize, super.key});

  /// The chosen voice.
  final int selected;

  final double fontSize;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<VoiceSampleBloc, VoiceSampleState, VoiceSamples>(
        selector: (state) => state.data,
        builder: (context, samples) {
          final colors = context.colors;
          // The words are those of the recording, whatever the language of the app.
          final spoken = lookupGeneratedLocalization(Locale(samples.russian ? 'ru' : 'en'));
          final voice = voices[samples.playing ?? selected];
          return ConstrainedBox(
            // Two lines for every voice: what is below does not move.
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(fontSize) * _lineHeight * 2,
            ),
            child: Text.rich(
              TextSpan(
                text: spoken.voiceSampleText(voice.name(spoken)),
                style: samples.playing == null
                    ? null
                    : TextStyle(backgroundColor: colors.spokenBackground, color: colors.spokenInk),
              ),
              locale: Locale(spoken.languageCode),
              style: TextStyle(
                fontFamily: AppFonts.reading,
                package: AppFonts.package,
                fontSize: fontSize,
                height: _lineHeight,
              ),
            ),
          );
        },
      );
}

/// The switch between the English and the Russian samples.
class VoiceSampleLanguage extends StatelessWidget {
  const VoiceSampleLanguage({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: Localization.of(context).voiceSampleLanguage,
    child: BlocSelector<VoiceSampleBloc, VoiceSampleState, bool>(
      selector: (state) => state.data.russian,
      builder: (context, russian) => SegmentedSwitch<bool>(
        shrinksLabels: true,
        // Each language by its own name, in both languages of the app.
        segments: const <bool, String>{false: 'English', true: 'Русский'},
        selected: russian,
        onChanged: (russian) =>
            context.read<VoiceSampleBloc>().add(VoiceSampleEvent.languageChanged(russian: russian)),
      ),
    ),
  );
}
