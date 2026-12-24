import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/markup_text.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The size of the voices, as the app speaks of it.
const int voiceMegabytes = voiceBytes ~/ 1000000;

/// The button that downloads the voices, with what they cost and the terms they come with.
class VoiceDownloadOffer extends StatelessWidget {
  const VoiceDownloadOffer({required this.onDownload, super.key});

  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final note = TextStyle(fontSize: 13, height: 1.4, color: context.colors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        UiButton.primary(label: localization.voicesDownload(voiceMegabytes), onPressed: onDownload),
        const SizedBox(height: 10),
        Text(localization.voicesFree, textAlign: TextAlign.center, style: note),
        // All of it opens the terms: the last words alone would be too small to touch.
        Semantics(
          link: true,
          child: InkWell(
            onTap: () => AppNavigator.rootOf(context)?.show(const VoiceTermsPage()),
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Center(
                heightFactor: 1,
                child: MarkupText(
                  localization.voicesTerms,
                  textAlign: TextAlign.center,
                  style: note,
                  styles: <String, TextStyle>{
                    'terms': TextStyle(
                      color: context.colors.ink,
                      decoration: TextDecoration.underline,
                    ),
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
