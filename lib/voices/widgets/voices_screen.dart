import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/titled_screen.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui/ui.dart' show UiButton;

/// The Voices tab. The voices themselves are not here yet, only the way to download them.
class VoicesScreen extends StatelessWidget {
  const VoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    return Stack(
      children: <Widget>[
        TitledScreen(title: localization.voicesTitle),
        BlocBuilder<VoiceDownloadBloc, VoiceDownloadState>(
          bloc: bloc,
          builder: (context, state) => state.data is VoicesReady
              ? const SizedBox.shrink()
              : Center(
                  child: UiButton.primary(
                    label: localization.downloadButton,
                    onPressed: () {
                      if (state.data is VoicesMissing) bloc.add(const VoiceDownloadEvent.start());
                      AppNavigator.rootOf(context)?.show(const VoiceDownloadPage());
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
