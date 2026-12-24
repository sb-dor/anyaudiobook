import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the samples that are heard below it: around every `VoiceList`. They stop when it goes, when
/// it is covered by a page or another tab, and when the app goes to the background. A sample pauses
/// the book that is read, and a book that is played stops the sample. What is below also tells of a
/// sample that failed.
class VoiceSampleConfigWidget extends StatefulWidget {
  const VoiceSampleConfigWidget({required this.child, super.key});

  final Widget child;

  @override
  State<VoiceSampleConfigWidget> createState() => _VoiceSampleConfigWidgetState();
}

class _VoiceSampleConfigWidgetState extends State<VoiceSampleConfigWidget> {
  // Made in didChangeDependencies, the first place that may ask for the language of the app.
  late final VoiceSampleBloc _bloc = VoiceSampleBloc(
    player: DependenciesScope.of(context).samplePlayer,
    russian: Localization.of(context).languageCode == 'ru',
  );
  late final ListeningBloc _listeningBloc = DependenciesScope.of(context).listeningBloc;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _stop);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A tab that is not shown is not visible; a page under another has its tickers off.
    if (!Visibility.of(context) || !TickerMode.valuesOf(context).enabled) _stop();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _bloc.close();
    super.dispose();
  }

  void _stop() => _bloc.add(const VoiceSampleEvent.stop());

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<VoiceSampleBloc, VoiceSampleState>(
        bloc: _bloc,
        listenWhen: (previous, state) =>
            previous.data.playing == null && state.data.playing != null,
        listener: (_, _) => _listeningBloc.add(const ListeningEvent.pause()),
      ),
      BlocListener<ListeningBloc, ListeningState>(
        bloc: _listeningBloc,
        listenWhen: (previous, state) => !previous.data.isPlaying && state.data.isPlaying,
        listener: (_, _) => _stop(),
      ),
    ],
    child: BlocProvider<VoiceSampleBloc>.value(value: _bloc, child: widget.child),
  );
}
