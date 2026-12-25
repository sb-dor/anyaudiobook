import 'package:anyaudiobook/_core/layout/fold_side.dart';
import 'package:anyaudiobook/_core/layout/listening_layout.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/widget/link_line.dart';
import 'package:anyaudiobook/_core/widget/message_bar.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_offer.dart';
import 'package:anyaudiobook/voices/widgets/voice_download_status.dart';
import 'package:anyaudiobook/voices/widgets/voice_sample_config_widget.dart';
import 'package:anyaudiobook/voices/widgets/voices_layout.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show UiButton;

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
            footerBuilder: (context, hasTerms) => _OnDevice(hasTerms: hasTerms),
            listEndBuilder: (context, hasTerms) => _Terms(hasOffer: hasTerms),
            fold: fold,
            leftHalf: halves ? leftHalfWidthOf(context) : null,
          ),
        ),
      ),
    );
  }
}

/// The terms of the voices. Where the offer to download them is shown, it has its own with it, unless
/// they are left to stand here.
class _Terms extends StatelessWidget {
  const _Terms({required this.hasOffer});

  /// Whether the terms of the offer stand here.
  final bool hasOffer;

  @override
  Widget build(BuildContext context) => BlocSelector<VoiceDownloadBloc, VoiceDownloadState, bool>(
    bloc: DependenciesScope.of(context).voiceDownloadBloc,
    selector: (state) => state.data is VoicesMissing,
    builder: (context, missing) => switch (missing) {
      true when hasOffer => const VoiceDownloadTerms(),
      true => const SizedBox.shrink(),
      false => LinkLine(
        Localization.of(context).voicesTermsAgain,
        onTap: () => showVoiceTerms(context),
      ),
    },
  );
}

/// What there is of the voices on this device, and what can be done about it.
class _OnDevice extends StatelessWidget {
  const _OnDevice({required this.hasTerms});

  /// Whether an offer to download them has its terms with it.
  final bool hasTerms;

  Future<void> _remove(BuildContext context) async {
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    final confirmed = await showDialog<bool>(
      context: context,
      anchorPoint: foldAnchorOf(context),
      builder: (context) => const _RemovalDialog(),
    );
    if (confirmed ?? false) bloc.add(const VoiceDownloadEvent.remove());
  }

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final bloc = DependenciesScope.of(context).voiceDownloadBloc;
    return BlocConsumer<VoiceDownloadBloc, VoiceDownloadState>(
      bloc: bloc,
      // Of what is there, only the removal can fail.
      listenWhen: (_, state) => state is VoiceDownload$ErrorState && state.data is VoicesReady,
      listener: (context, _) => showMessage(context, localization.voicesNotRemoved),
      builder: (context, state) => switch (state.data) {
        VoicesReady() => VoiceStatusRow(
          text: localization.voicesUse(voiceMegabytes),
          action: UiButton.secondary(
            label: localization.voicesRemove,
            icon: Icons.delete_outline,
            onPressed: state is VoiceDownload$ProcessingState ? null : () => _remove(context),
          ),
        ),
        _ => VoiceDownloadStatus(hasTerms: hasTerms),
      },
    );
  }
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
      insetPadding: dialogInsetsOf(context),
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
