import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:anyaudiobook/voices/widgets/voice_list.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample_config_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The voices as the content of a bottom sheet: the language of the samples and the list, which
/// scroll, and under them what went wrong with a sample. A SnackBar would be behind the sheet. Both
/// keep their end clear of the system's bar at the bottom.
class VoicePicker extends StatelessWidget {
  const VoicePicker({
    required this.selected,
    required this.defaultVoice,
    required this.onSelected,
    super.key,
  });

  /// The chosen voice.
  final int selected;

  /// The voice to call the default.
  final int defaultVoice;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => VoiceSampleConfigWidget(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: <Widget>[
                const Align(alignment: Alignment.centerLeft, child: VoiceSampleLanguage()),
                VoiceList(selected: selected, defaultVoice: defaultVoice, onSelected: onSelected),
              ],
            ),
          ),
        ),
        const _SampleFailure(),
      ],
    ),
  );
}

/// Says that the last sample could not be played, until another one is.
class _SampleFailure extends StatelessWidget {
  const _SampleFailure();

  @override
  Widget build(BuildContext context) => BlocBuilder<VoiceSampleBloc, VoiceSampleState>(
    // The state after a failure is silence: the message stays through it.
    buildWhen: (_, state) =>
        state is VoiceSample$ErrorState || state is VoiceSample$ProcessingState,
    builder: (context, state) => state is VoiceSample$ErrorState
        ? Padding(
            padding: EdgeInsets.fromLTRB(24, 12, 24, 16 + MediaQuery.paddingOf(context).bottom),
            child: Semantics(
              liveRegion: true,
              child: Text(
                Localization.of(context).voiceSampleFailed,
                style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.error),
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}
