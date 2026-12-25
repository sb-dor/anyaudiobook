import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_offer.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample_config_widget.dart';
import 'package:anyaudiobook/voices/widgets/voices_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The first launch: which voice is to read. The choice is kept as it is made, and the first launch
/// is over once the voices are asked for.
class VoiceChoiceScreen extends StatelessWidget {
  const VoiceChoiceScreen({super.key});

  void _download(BuildContext context) {
    final dependencies = DependenciesScope.of(context);
    dependencies.settingsBloc.add(const SettingsEvent.voiceChosen());
    final voices = dependencies.voiceDownloadBloc..add(const VoiceDownloadEvent.start());
    AppNavigator.change(
      context,
      (_) => <AppPage>[
        const HomePage(),
        // The page of the download goes when they arrive, so it must not come after that.
        if (voices.state.data is! VoicesReady) const VoiceDownloadPage(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = DependenciesScope.of(context).settingsBloc;
    final fold = context.listeningLayout.fold;
    final left = MediaQuery.paddingOf(context).left;
    return Scaffold(
      body: VoiceSampleConfigWidget(
        child: BlocSelector<SettingsBloc, SettingsState, int>(
          bloc: settings,
          selector: (state) => state.data.defaultVoice,
          builder: (context, voice) => VoicesLayout(
            title: Localization.of(context).voiceChoiceTitle,
            titleStyle: const TextStyle(
              fontSize: 32,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -.48,
            ),
            selected: voice,
            onSelected: (voice) => settings.add(SettingsEvent.defaultVoiceChanged(voice)),
            footerBuilder: (context, hasTerms) =>
                VoiceDownloadOffer(hasTerms: hasTerms, onDownload: () => _download(context)),
            listEndBuilder: (context, hasTerms) => hasTerms ? const VoiceDownloadTerms() : null,
            fold: fold,
            // No tabs stand beside this page.
            halves: fold != null && fold.height > fold.width
                ? (left: fold.left - left, gap: fold.width)
                : null,
          ),
        ),
      ),
    );
  }
}
