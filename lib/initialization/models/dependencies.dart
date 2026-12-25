import 'package:analytics/analytics.dart';
import 'package:anyaudiobook/_core/telemetry/telemetry_setup.dart';
import 'package:anyaudiobook/book_adding/data/book_adding_repository.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/book_deletion/data/book_deletion_repository.dart';
import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/initialization/widget/dependencies_scope.dart';
import 'package:anyaudiobook/library/data/library_repository.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/note_deletion/data/note_deletion_repository.dart';
import 'package:anyaudiobook/note_editing/data/note_editing_repository.dart';
import 'package:anyaudiobook/notes/data/notes_repository.dart';
import 'package:anyaudiobook/saved_places/data/saved_places_repository.dart';
import 'package:anyaudiobook/settings/bloc/settings_bloc.dart';
import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voices/data/sample_player.dart';
import 'package:database/database.dart';
import 'package:flutter/widgets.dart';
import 'package:l/l.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template dependencies}
/// Application dependencies.
/// {@endtemplate}
class Dependencies {
  /// {@macro dependencies}
  Dependencies();

  /// The state from the closest instance of this class.
  ///
  /// {@macro dependencies}
  factory Dependencies.of(BuildContext context) => DependenciesScope.of(context);

  /// Injest dependencies to the widgets tree.
  Widget inject({required Widget child, Key? key}) =>
      DependenciesScope(dependencies: this, key: key, child: child);

  /// Key-value storage with a read cache.
  late final SharedPreferencesWithCache sharedPreferences;

  /// The theme, reading size, speed and voice the user chose.
  late final SettingsBloc settingsBloc;

  /// The voices on this device and their download.
  late final VoiceDownloadBloc voiceDownloadBloc;

  /// Plays the samples of the voices.
  late final ISamplePlayer samplePlayer;

  /// The books, their text, notes and saved places.
  late final AppDatabase database;

  /// The books as the library lists them.
  late final ILibraryRepository libraryRepository;

  /// Turns a chosen file into a book.
  late final IBookAddingRepository bookAddingRepository;

  /// Lets the user choose a book file.
  late final IBookFilePicker bookFilePicker;

  /// One book, to look at and to change.
  late final IBookDetailsRepository bookDetailsRepository;

  /// Takes books out of the library.
  late final IBookDeletionRepository bookDeletionRepository;

  /// The sentences marked to come back to.
  late final ISavedPlacesRepository savedPlacesRepository;

  /// The notes, to look at.
  late final INotesRepository notesRepository;

  /// Writes notes.
  late final INoteEditingRepository noteEditingRepository;

  /// Deletes notes.
  late final INoteDeletionRepository noteDeletionRepository;

  /// The open book and the voice that reads it, on whatever screen the user is.
  late final ListeningBloc listeningBloc;

  /// What closes the listening, in order: before the database, which the last place goes into.
  final List<Future<void> Function()> listeningClosers = <Future<void> Function()>[];

  /// Sends analytics: Firebase Analytics or the log, as the project was created
  /// (`packages/analytics`, docs/rules/analytics.md). Controllers get it in their constructor.
  late final IAnalyticsReporter analytics;

  /// What the steps have opened, for a start that fails at a later one: closed last first, so that
  /// the next try does not open a second one beside it.
  final List<Future<void> Function()> failedStartClosers = <Future<void> Function()>[];

  /// The error log, the queue and the sender of crash reports; `null` on the web and when
  /// `logs.sqlite` could not be opened (the app works on, errors go to the console).
  TelemetryRuntime? telemetryRuntime;

  /// What closes the error log, in order (the sender and `logs.sqlite`, then the crash reporter);
  /// filled by the "Error log" step.
  final List<Future<void> Function()> errorLogClosers = <Future<void> Function()>[];

  Future<void>? _errorLogClosed;

  /// Closes the error log: last in `$disposeApp`, and after a failed startup. The second call waits
  /// for the first and does nothing more.
  Future<void> closeErrorLog() => _errorLogClosed ??= () async {
    for (final close in errorLogClosers) {
      try {
        await close();
      } on Object catch (error, stackTrace) {
        // The log is closing: the console is all that is left.
        l.w('Closing the error log failed: $error', stackTrace);
      }
    }
  }();

  @override
  String toString() => 'Dependencies{}';
}
