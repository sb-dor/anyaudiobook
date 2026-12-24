import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/_core/widget/link_line.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_offer.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample_config_widget.dart';
import 'package:anyaudiobook/voices/widgets/voices_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The Voices tab: the voices with their samples, the default one marked, and what there is of them
/// on this device.
class VoicesScreen extends StatelessWidget {
  const VoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = DependenciesScope.of(context).settingsBloc;
    final layout = context.listeningLayout;
    final fold = layout.fold;
    final halves = switch (layout.panes) {
      ListeningPanes.foldAcross || ListeningPanes.textOnly => false,
      ListeningPanes.textAndPane || ListeningPanes.chaptersTextNotes => true,
    };
    return Scaffold(
      body: VoiceSampleConfigWidget(
        child: SafeArea(
          bottom: false,
          child: BlocSelector<SettingsBloc, SettingsState, int>(
            bloc: settings,
            selector: (state) => state.data.defaultVoice,
            builder: (context, voice) => VoicesLayout(
              title: Localization.of(context).voicesTitle,
              titleStyle: TextStyle(
                fontSize: layout.tabs == TabsPlace.leftRail ? 34 : 30,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: -.3,
              ),
              selected: voice,
              onSelected: (voice) => settings.add(SettingsEvent.defaultVoiceChanged(voice)),
              footer: const _OnDevice(),
              listEnd: const _Terms(),
              halves: halves ? (left: leftHalfWidthOf(context), gap: fold?.width ?? 0) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// The terms of the voices, where the offer to download them, which has its own, is not shown.
class _Terms extends StatelessWidget {
  const _Terms();

  @override
  Widget build(BuildContext context) => BlocSelector<VoiceDownloadBloc, VoiceDownloadState, bool>(
    bloc: DependenciesScope.of(context).voiceDownloadBloc,
    selector: (state) => state.data is VoicesMissing,
    builder: (context, missing) => missing
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: LinkLine(
              Localization.of(context).voicesTermsAgain,
              onTap: () => showVoiceTerms(context),
            ),
          ),
  );
}

/// What there is of the voices on this device, and what can be done about it.
class _OnDevice extends StatelessWidget {
  const _OnDevice();

  Future<void> _remove(BuildContext context) async {
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _RemovalDialog(),
    );
    if (confirmed ?? false) bloc.add(const VoiceDownloadEvent.remove());
  }

  void _showDownload(BuildContext context) =>
      AppNavigator.rootOf(context)?.show(const VoiceDownloadPage());

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    return BlocConsumer<VoiceDownloadBloc, VoiceDownloadState>(
      bloc: bloc,
      // Of what is there, only the removal can fail.
      listenWhen: (_, state) => state is VoiceDownload$ErrorState && state.data is VoicesReady,
      listener: (context, _) =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(localization.voicesNotRemoved))),
      builder: (context, state) => switch (state.data) {
        VoicesReady() => _StatusRow(
          text: localization.voicesUse(voiceMegabytes),
          action: UiButton.secondary(
            label: localization.voicesRemove,
            icon: Icons.delete_outline,
            onPressed: state is VoiceDownload$ProcessingState ? null : () => _remove(context),
          ),
        ),
        VoicesMissing() => VoiceDownloadOffer(
          onDownload: () {
            bloc.add(const VoiceDownloadEvent.start());
            _showDownload(context);
          },
        ),
        final data => _StatusRow(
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
            onPressed: () => _showDownload(context),
          ),
        ),
      },
    );
  }
}

/// A line of words with a button at its right, or under it where large text leaves no room.
class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.text, required this.action});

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

/// Asks before the voices are removed; `true` for yes.
class _RemovalDialog extends StatelessWidget {
  const _RemovalDialog();

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final buttonStyle = TextButton.styleFrom(
      minimumSize: const Size(48, 48),
      visualDensity: VisualDensity.standard,
    );
    return AlertDialog(
      scrollable: true,
      title: Text(localization.voicesRemoveQuestion),
      content: Text(localization.voicesRemoveText(voiceMegabytes)),
      actions: <Widget>[
        TextButton(
          style: buttonStyle,
          onPressed: () => Navigator.pop(context),
          child: Text(localization.cancelButton),
        ),
        TextButton(
          style: buttonStyle.copyWith(
            foregroundColor: WidgetStatePropertyAll<Color>(Theme.of(context).colorScheme.error),
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(localization.voicesRemove),
        ),
      ],
    );
  }
}
