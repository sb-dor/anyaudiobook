import 'package:anyaudiobook/_core/layout/device_kind.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/widget/page_frame.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show AppColorsContext, UiButton;

/// The size of [bytes] as the app speaks of it.
int _megabytes(int bytes) => bytes ~/ 1000000;

/// How much of the voices has arrived, or why they did not.
class VoiceDownloadScreen extends StatelessWidget {
  const VoiceDownloadScreen({
    required this.bloc,
    required this.voice,
    required this.onAddBook,
    super.key,
  });

  final VoiceDownloadBloc bloc;

  /// The voice the user waits for, an index into [voices].
  final int voice;

  final VoidCallback onAddBook;

  @override
  Widget build(BuildContext context) => BlocBuilder<VoiceDownloadBloc, VoiceDownloadState>(
    bloc: bloc,
    buildWhen: (previous, current) => previous.data != current.data,
    builder: (context, state) => switch (state.data) {
      VoicesFailed(:final problem) => _Problem(
        problem: problem,
        onRetry: () => bloc.add(const VoiceDownloadEvent.start()),
      ),
      final data => _Arriving(
        voice: voice,
        done: switch (data) {
          VoicesDownloading(:final done) || VoicesPaused(:final done) => done,
          VoicesReady() => voiceBytes,
          VoicesMissing() || VoicesFailed() => 0,
        },
        onPause: data is VoicesDownloading
            ? () => bloc.add(const VoiceDownloadEvent.pause())
            : null,
        onResume: data is VoicesPaused ? () => bloc.add(const VoiceDownloadEvent.resume()) : null,
        onAddBook: onAddBook,
      ),
    },
  );
}

class _Arriving extends StatelessWidget {
  const _Arriving({
    required this.voice,
    required this.done,
    required this.onPause,
    required this.onResume,
    required this.onAddBook,
  });

  final int voice;

  /// Bytes of [voiceBytes].
  final int done;

  /// Null unless the download runs.
  final VoidCallback? onPause;

  /// Null unless it is paused.
  final VoidCallback? onResume;

  final VoidCallback onAddBook;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    final note = TextStyle(fontSize: 15, height: 1.4, color: colors.muted);
    return PageFrame(
      closeLabel: localization.closeButton,
      onClose: () => AppNavigator.pop(context),
      actions: <Widget>[
        Text(localization.voicesPickBook, style: note),
        UiButton.primary(label: localization.libraryAddBook, icon: Icons.add, onPressed: onAddBook),
      ],
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            localization.voicesOnTheWay(voices[voice].name(localization)),
            style: const TextStyle(
              fontSize: 32,
              height: 1.12,
              fontWeight: FontWeight.w700,
              letterSpacing: -.48,
            ),
          ),
        ),
        const SizedBox(height: 28),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.line),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Under each other where large text leaves no room for both.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      localization.voicesArrived(_megabytes(done), _megabytes(voiceBytes)),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                    ),
                    if (onPause ?? onResume case final VoidCallback onPressed)
                      _TextButton(
                        label: onPause != null
                            ? localization.voicesPause
                            : localization.voicesResume,
                        onPressed: onPressed,
                      )
                    else
                      const SizedBox(height: kMinInteractiveDimension),
                  ],
                ),
                const SizedBox(height: 8),
                Semantics(
                  label: localization.voicesArrivedPercent(done * 100 ~/ voiceBytes),
                  child: ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: done / voiceBytes,
                      minHeight: 12,
                      borderRadius: BorderRadius.circular(6),
                      color: colors.voice,
                      backgroundColor: colors.line,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(localization.voicesCarryOn, style: note),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TextButton extends StatelessWidget {
  const _TextButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Transform.translate(
    // Its text ends where the bar below ends.
    offset: const Offset(12, 0),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: context.colors.ink,
        minimumSize: const Size(0, kMinInteractiveDimension),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    ),
  );
}

class _Problem extends StatelessWidget {
  const _Problem({required this.problem, required this.onRetry});

  final VoiceDownloadProblem problem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localization = Localization.of(context);
    final colors = context.colors;
    final size = _megabytes(voiceBytes);
    final (icon, title, text) = switch (problem) {
      VoiceDownloadProblem.noSpace => (
        Icons.storage_outlined,
        localization.noSpaceTitle,
        switch (deviceKindOf(context)) {
          DeviceKind.phone => localization.voicesNoSpacePhone(size),
          DeviceKind.tablet => localization.voicesNoSpaceTablet(size),
          DeviceKind.mac => localization.voicesNoSpaceMac(size),
        },
      ),
      VoiceDownloadProblem.noConnection => (
        Icons.cloud_off_outlined,
        localization.voicesStoppedTitle,
        localization.voicesStoppedText,
      ),
      VoiceDownloadProblem.damaged => (
        Icons.error_outline,
        localization.voicesDamagedTitle,
        localization.voicesDamagedText,
      ),
      VoiceDownloadProblem.other => (
        Icons.error_outline,
        localization.voicesStoppedTitle,
        localization.voicesFailedText,
      ),
    };
    return PageFrame(
      closeLabel: localization.closeButton,
      onClose: () => AppNavigator.pop(context),
      centered: true,
      actions: <Widget>[
        UiButton.primary(
          label: localization.tryAgainButton,
          icon: Icons.refresh,
          onPressed: onRetry,
        ),
      ],
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(color: colors.line),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, size: 30, color: colors.ink),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          child: Text(
            title,
            style: const TextStyle(fontSize: 28, height: 1.18, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 20),
        Text(text, style: TextStyle(fontSize: 17, height: 1.5, color: colors.muted)),
      ],
    );
  }
}
