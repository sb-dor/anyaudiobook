import 'package:anyaudiobook/home/widgets/home_screen.dart';
import 'package:anyaudiobook/home/widgets/home_tabs.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns what lives as long as the tabs: which one is on show. Tells the listening what it has to know
/// of the voices on the device and of the settings, and the download of the voices when the app
/// leaves the front and when it is back.
class HomeConfigWidget extends StatefulWidget {
  const HomeConfigWidget({super.key});

  @override
  State<HomeConfigWidget> createState() => _HomeConfigWidgetState();
}

class _HomeConfigWidgetState extends State<HomeConfigWidget> {
  final ValueNotifier<HomeTab> _tab = ValueNotifier<HomeTab>(HomeTab.library);
  late final ListeningBloc _listeningBloc;
  late final VoiceDownloadBloc _voiceDownloadBloc;
  late final SettingsBloc _settingsBloc;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final dependencies = DependenciesScope.of(context);
    _listeningBloc = dependencies.listeningBloc;
    _voiceDownloadBloc = dependencies.voiceDownloadBloc;
    _settingsBloc = dependencies.settingsBloc;
    // The look for them may be over by now.
    _tellVoices(_voiceDownloadBloc.state);
    _lifecycle = AppLifecycleListener(
      // At the first sign: once the app is in the background, iOS puts off what it asks for.
      onInactive: () => _voiceDownloadBloc.add(const VoiceDownloadEvent.left()),
      onResume: () => _voiceDownloadBloc.add(const VoiceDownloadEvent.returned()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _tab.dispose();
    super.dispose();
  }

  void _tellVoices(VoiceDownloadState state) =>
      _listeningBloc.add(ListeningEvent.voicesChanged(_directoryOf(state)));

  static String? _directoryOf(VoiceDownloadState state) => switch (state.data) {
    VoicesReady(:final directory) => directory,
    _ => null,
  };

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<VoiceDownloadBloc, VoiceDownloadState>(
        bloc: _voiceDownloadBloc,
        listenWhen: (previous, state) => _directoryOf(previous) != _directoryOf(state),
        listener: (_, state) => _tellVoices(state),
      ),
      BlocListener<SettingsBloc, SettingsState>(
        bloc: _settingsBloc,
        listenWhen: (previous, state) => previous.data.speed != state.data.speed,
        listener: (_, state) => _listeningBloc.add(ListeningEvent.speedChanged(state.data.speed)),
      ),
      BlocListener<SettingsBloc, SettingsState>(
        bloc: _settingsBloc,
        listenWhen: (previous, state) => previous.data.defaultVoice != state.data.defaultVoice,
        listener: (_, state) =>
            _listeningBloc.add(ListeningEvent.defaultVoiceChanged(state.data.defaultVoice)),
      ),
    ],
    child: HomeScreen(tab: _tab),
  );
}
