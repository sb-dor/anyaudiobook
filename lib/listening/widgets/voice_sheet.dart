import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/listening_sheet.dart';
import 'package:anyaudiobook/voices/widgets/voice_picker.dart';
import 'package:flutter/widgets.dart';

/// Lets the listener hear the voices and give the open book another one.
Future<void> showVoiceSheet(BuildContext context) async {
  final dependencies = DependenciesScope.of(context);
  final bloc = dependencies.listeningBloc;
  final current = bloc.state.data.book?.voice;
  if (current == null) return;
  final voice = await showListeningSheet<int>(
    context,
    builder: (context) => ListeningSheet(
      title: Localization.of(context).bookVoice,
      child: VoicePicker(
        selected: current,
        defaultVoice: dependencies.settingsBloc.state.data.defaultVoice,
        onSelected: (voice) => Navigator.pop(context, voice),
      ),
    ),
  );
  if (voice != null && voice != current) bloc.add(ListeningEvent.voiceChanged(voice));
}
