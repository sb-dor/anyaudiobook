import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/link_line.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// Opens the terms the voices come with.
void showVoiceTerms(BuildContext context) =>
    AppNavigator.rootOf(context)?.show(const VoiceTermsPage());

/// The button that downloads the voices, with what they cost and the terms they come with.
class VoiceDownloadOffer extends StatelessWidget {
  const VoiceDownloadOffer({required this.onDownload, this.hasTerms = true, super.key});

  final VoidCallback onDownload;

  /// Whether [VoiceDownloadTerms] stand under the button; without them they stand elsewhere on the
  /// page.
  final bool hasTerms;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: <Widget>[
      UiButton.primary(
        label: Localization.of(context).voicesDownload(voiceMegabytes),
        onPressed: onDownload,
      ),
      if (hasTerms) const VoiceDownloadTerms(),
    ],
  );
}

/// What the voices cost, and the terms that are accepted by downloading them.
class VoiceDownloadTerms extends StatelessWidget {
  const VoiceDownloadTerms({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          localization.voicesFree,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, height: 1.4, color: context.colors.muted),
        ),
        LinkLine(
          localization.voicesTerms,
          textAlign: TextAlign.center,
          onTap: () => showVoiceTerms(context),
        ),
      ],
    );
  }
}
