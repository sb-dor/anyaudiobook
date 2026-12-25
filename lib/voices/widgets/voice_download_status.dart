import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_offer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The download of the voices while they are not on this device: the offer, or how far it is with a
/// button that shows it. Nothing once they are there.
class VoiceDownloadStatus extends StatelessWidget {
  const VoiceDownloadStatus({this.hasTerms = true, super.key});

  /// Whether the offer has its terms with it.
  final bool hasTerms;

  void _show(BuildContext context) => AppNavigator.rootOf(context)?.show(const VoiceDownloadPage());

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    return BlocBuilder<VoiceDownloadBloc, VoiceDownloadState>(
      bloc: bloc,
      builder: (context, state) => switch (state.data) {
        VoicesReady() => const SizedBox.shrink(),
        VoicesMissing() => VoiceDownloadOffer(
          hasTerms: hasTerms,
          onDownload: () {
            bloc.add(const VoiceDownloadEvent.start());
            _show(context);
          },
        ),
        final data => VoiceStatusRow(
          text: switch (data) {
            VoicesDownloading(:final done) => localization.voicesDownloading(
              megabytesOf(done),
              voiceMegabytes,
            ),
            VoicesPaused(:final done) => localization.voicesPaused(
              megabytesOf(done),
              voiceMegabytes,
            ),
            _ => localization.voicesStoppedTitle,
          },
          action: UiButton.secondary(
            label: localization.voicesShowDownload,
            onPressed: () => _show(context),
          ),
        ),
      },
    );
  }
}

/// A line of words with a button at its right, or under it where large text leaves no room.
class VoiceStatusRow extends StatelessWidget {
  const VoiceStatusRow({required this.text, required this.action, super.key});

  final String text;
  final Widget action;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: <Widget>[
      Text(text, style: TextStyle(fontSize: 15, color: context.colors.muted)),
      action,
    ],
  );
}
