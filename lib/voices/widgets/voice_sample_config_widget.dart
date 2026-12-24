import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Owns the samples that are heard below it: around every `VoiceList`. They stop when it goes, when
/// it is covered by a page or another tab, and when the app goes to the background.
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
  Widget build(BuildContext context) => BlocProvider<VoiceSampleBloc>.value(
    value: _bloc,
    child: BlocListener<VoiceSampleBloc, VoiceSampleState>(
      listenWhen: (_, state) => state is VoiceSample$ErrorState,
      listener: (context, _) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(Localization.of(context).voiceSampleFailed))),
      child: widget.child,
    ),
  );
}
