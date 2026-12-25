import 'dart:async';
import 'dart:io';

import 'package:analytics/analytics.dart';
import 'package:anyaudiobook/_core/constant/config.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/telemetry/error_util.dart';
import 'package:anyaudiobook/_core/telemetry/expected_failure.dart';
import 'package:anyaudiobook/_core/telemetry/telemetry_setup.dart';
import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_adding/data/pdf_text_source.dart';
import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/data/listening_repository.dart';
import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/narration/data/work_activity.dart';
import 'package:anyaudiobook/note_deletion/data/note_deletion_repository.dart';
import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/saved_places/data/saved_places_repository.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/data/background_file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voices/data/sample_player.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:l/l.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Initializes the app and returns a [Dependencies] object.
///
/// When a step fails, the error is reported (fatal) while the error log is still open, the log is
/// closed, and an [InitializationException] is thrown.
Future<Dependencies> $initializeDependencies({
  void Function(int progress, String message)? onProgress,
  @visibleForTesting Map<String, InitializationStep>? steps,
}) async {
  final run = steps ?? _initializationSteps;
  final dependencies = Dependencies();
  final totalSteps = run.length;
  var currentStep = 0;
  for (final step in run.entries) {
    final stopwatch = Stopwatch()..start();
    try {
      currentStep++;
      final percent = (currentStep * 100 ~/ totalSteps).clamp(0, 100);
      onProgress?.call(percent, step.key);
      l.v6('Initialization | $currentStep/$totalSteps ($percent%) | "${step.key}"');
      await step.value(dependencies);
      l.v6('Initialization | "${step.key}" took ${stopwatch.elapsedMilliseconds} ms');
    } on Object catch (error, stackTrace) {
      // Before the log closes: a report after that is lost.
      await ErrorUtil.logError(error, stackTrace, hint: 'STARTUP ERROR', fatal: true);
      // Close what the finished steps opened, the error log last.
      for (final close in dependencies.failedStartClosers.reversed) {
        try {
          await close();
        } on Object catch (error, stackTrace) {
          await ErrorUtil.logError(error, stackTrace, hint: 'STARTUP CLOSE ERROR');
        }
      }
      await ErrorUtil.settled();
      await dependencies.closeErrorLog();
      Error.throwWithStackTrace(InitializationException(step.key, error), stackTrace);
    }
  }
  return dependencies;
}

/// A startup step failed; [$initializeDependencies] has already reported it.
final class InitializationException implements Exception {
  /// Creates the exception for the [step] that failed with [error].
  const InitializationException(this.step, this.error);

  /// The name of the step.
  final String step;

  /// What the step threw.
  final Object error;

  @override
  String toString() => 'Initialization failed at step "$step": $error';
}

/// Fills its part of [Dependencies].
typedef InitializationStep = FutureOr<void> Function(Dependencies dependencies);

final Map<String, InitializationStep> _initializationSteps = <String, InitializationStep>{
  // First, so every later step and its failure is in the log (docs/rules/dependencies.md, "The
  // error log and the reporter").
  'Error log': (dependencies) async => dependencies.telemetryRuntime = await startTelemetryLog(
    appVersion: Config.appVersion,
    isExpected: isExpectedFailure,
    projectPackages: projectPackages,
    defer: (name, step) => dependencies.errorLogClosers.add(step),
  ),
  // Never fails: without a service the events go to the log (docs/rules/analytics.md).
  'Analytics': (dependencies) async => dependencies.analytics = await createAnalyticsReporter(),
  'Open shared preferences': (dependencies) async =>
      dependencies.sharedPreferences = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(),
      ),
  // Before the first frame: the theme is drawn from the stored choice at once.
  'Load settings': (dependencies) async {
    final repository = SettingsRepositoryImpl(preferences: dependencies.sharedPreferences);
    final bloc = dependencies.settingsBloc = SettingsBloc(
      repository: repository,
      initialState: SettingsState.idle(data: await repository.load()),
    );
    dependencies.failedStartClosers.add(bloc.close);
  },
  'Voices': voicesStep(),
  // No later step can fail and leave it open. The file is opened on its own isolate, in the folder
  // only the app sees.
  'Database': databaseStep(),
  // Constructors only: nothing here can fail.
  'Repositories': (dependencies) => dependencies
    ..libraryRepository = LibraryRepositoryImpl(database: dependencies.database)
    ..bookAddingRepository = BookAddingRepositoryImpl(
      database: dependencies.database,
      pdfTextSource: const PdfTextSource(),
    )
    ..bookFilePicker = BookFilePicker()
    ..bookDetailsRepository = BookDetailsRepositoryImpl(database: dependencies.database)
    ..bookDeletionRepository = BookDeletionRepositoryImpl(database: dependencies.database)
    ..savedPlacesRepository = SavedPlacesRepositoryImpl(database: dependencies.database)
    ..notesRepository = NotesRepositoryImpl(database: dependencies.database)
    ..noteEditingRepository = NoteEditingRepositoryImpl(database: dependencies.database)
    ..noteDeletionRepository = NoteDeletionRepositoryImpl(database: dependencies.database),
  // Constructors only, as above: the voices, the player and the service of the system start with the
  // first book that is played.
  'Listening': _listeningStep,
};

void _listeningStep(Dependencies dependencies) {
  final settingsBloc = dependencies.settingsBloc;
  final sound = SoundSession(onError: _reportListening);
  final output = AudioOutput(
    // The session tells of calls and headphones: the player must not act on them as well.
    player: AudioPlayer(handleInterruptions: false),
    onError: _reportListening,
  );
  final narrator = BookNarrator(
    output: output,
    speechMaker: (voices) => SpeechMaker(voices, onError: _reportListening),
    activity: const WorkActivity(),
    onError: _reportListening,
  );
  final bloc = ListeningBloc(
    repository: ListeningRepositoryImpl(
      database: dependencies.database,
      defaultVoice: () => settingsBloc.state.data.defaultVoice,
    ),
    narrator: narrator,
    controls: MediaControls(labels: _mediaLabels),
    sound: sound,
    speed: settingsBloc.state.data.speed,
  );
  dependencies
    ..samplePlayer = SamplePlayer(sound: sound)
    ..listeningBloc = bloc
    ..listeningClosers.addAll(<Future<void> Function()>[bloc.close, narrator.close, output.close]);
}

/// The errors of the voice hold no text of a book.
void _reportListening(Object error, StackTrace stackTrace) =>
    unawaited(ErrorUtil.logError(error, stackTrace, hint: 'Listening'));

/// The words for the lock screen, in the language of the device: it is no part of the app.
MediaLabels _mediaLabels() {
  final localization = Localization.ofDevice();
  return MediaLabels(
    channel: localization.listeningChannel,
    play: localization.listeningPlay,
    pause: localization.listeningPause,
    next: localization.listeningNextSentence,
    previous: localization.listeningPreviousSentence,
  );
}

/// The step that opens the voices. The look at their files goes on behind the first frame.
@visibleForTesting
InitializationStep voicesStep({
  Future<Directory> Function() supportDirectory = getApplicationSupportDirectory,
}) => (dependencies) async {
  final folder = await _folder(supportDirectory);
  final bloc = dependencies.voiceDownloadBloc = VoiceDownloadBloc(
    repository: VoiceDownloadRepositoryImpl(
      downloader: BackgroundFileDownloader(supportDirectory: folder, folder: voicesRoot),
      preferences: dependencies.sharedPreferences,
      supportDirectory: folder,
      baseUrl: Config.voiceBaseUrl,
    ),
  )..add(const VoiceDownloadEvent.check());
  dependencies.failedStartClosers.add(bloc.close);
};

/// The step that opens the database.
@visibleForTesting
InitializationStep databaseStep({
  Future<Directory> Function() supportDirectory = getApplicationSupportDirectory,
  Future<Directory> Function() temporaryDirectory = getTemporaryDirectory,
}) => (dependencies) async {
  dependencies.database = AppDatabase.defaults(
    name: 'anyaudiobook',
    directory: await _folder(supportDirectory),
    temporaryDirectory: await _folder(temporaryDirectory),
  );
};

/// The path of the folder [find] gives. The error of one that cannot be made holds its path, and so
/// the user's name: only its type and the code of the system go on.
Future<String> _folder(Future<Directory> Function() find) async {
  // The web has no folders: the database is kept by the browser.
  if (kIsWeb) return '';
  try {
    return (await find()).path;
  } on Object catch (error, stackTrace) {
    Error.throwWithStackTrace(
      StorageFolderException(
        '${error.runtimeType}',
        error is FileSystemException ? error.osError?.errorCode : null,
      ),
      stackTrace,
    );
  }
}

/// A folder the app keeps its data in cannot be had.
final class StorageFolderException implements Exception {
  const StorageFolderException(this.errorType, this.osErrorCode);

  final String errorType;
  final int? osErrorCode;

  @override
  String toString() => 'StorageFolderException($errorType, OS error $osErrorCode)';
}
