import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/link_line.dart';
import 'package:anyaudiobook/_core/widget/page_frame.dart';
import 'package:anyaudiobook/voices/data/voice_licence.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The licence of the voices, to be read before they are downloaded.
class VoiceTermsScreen extends StatefulWidget {
  const VoiceTermsScreen({super.key});

  @override
  State<VoiceTermsScreen> createState() => _VoiceTermsScreenState();
}

class _VoiceTermsScreenState extends State<VoiceTermsScreen> {
  final Future<LicenseEntry> _licence = loadVoiceLicence();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    return PageFrame(
      closeLabel: localization.closeButton,
      onClose: () => AppNavigator.pop(context),
      actions: const <Widget>[],
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            localization.voicesTermsTitle,
            style: const TextStyle(fontSize: 28, height: 1.18, fontWeight: FontWeight.w700),
          ),
        ),
        LinkLine(
          localization.allLicences,
          onTap: () => AppNavigator.push(context, const LicencesPage()),
        ),
        const SizedBox(height: 8),
        FutureBuilder<LicenseEntry>(
          future: _licence,
          builder: (context, snapshot) => switch (snapshot) {
            AsyncSnapshot(hasError: true) => Text(localization.somethingWentWrong),
            AsyncSnapshot(:final data?) => _Paragraphs(paragraphs: data.paragraphs.toList()),
            // Read from the app itself: there within a frame or two.
            _ => const SizedBox.shrink(),
          },
        ),
      ],
    );
  }
}

class _Paragraphs extends StatelessWidget {
  const _Paragraphs({required this.paragraphs});

  final List<LicenseParagraph> paragraphs;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: <Widget>[
      for (final LicenseParagraph(:text, :indent) in paragraphs)
        if (indent == LicenseParagraph.centeredIndent)
          Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.5))
        else
          Padding(
            padding: EdgeInsetsDirectional.only(start: 16.0 * indent),
            child: Text(text, style: const TextStyle(fontSize: 15, height: 1.5)),
          ),
    ],
  );
}
