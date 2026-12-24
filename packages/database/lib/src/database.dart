import 'package:database/src/books_table.dart';
import 'package:database/src/chapters_table.dart';
import 'package:database/src/database_exception.dart';
import 'package:database/src/notes_table.dart';
import 'package:database/src/saved_places_table.dart';
import 'package:database/src/sentences_table.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// {@template database}
/// The drift-managed database of the app: the books, their text, notes and saved places. The error
/// log is not here, it has its own `logs.sqlite` (the telemetry module).
///
/// A statement that fails throws a [DatabaseException], which holds none of its values.
/// {@endtemplate}
@DriftDatabase(tables: [Books, Chapters, Sentences, Notes, SavedPlaces])
class AppDatabase extends _$AppDatabase {
  /// {@macro database}
  AppDatabase(QueryExecutor executor) : super(_guarded(executor));

  /// {@macro database}
  ///
  /// The file `$name.sqlite` is in [directory], on a background isolate, so no statement holds the
  /// UI. SQLite keeps its temporary files in [temporaryDirectory]. Logging of statements stays off:
  /// their values are the text of books.
  ///
  /// Both are paths found by the caller: drift opens the connection at once and an error of looking
  /// for a folder would leave it uncaught, with the path in it.
  AppDatabase.defaults({
    required String name,
    required String directory,
    required String temporaryDirectory,
  }) : this(
         driftDatabase(
           name: name,
           native: DriftNativeOptions(
             shareAcrossIsolates: true,
             databaseDirectory: () async => directory,
             tempDirectoryPath: () async => temporaryDirectory,
           ),
           // TODO(Sizzle): Update the sqlite3Wasm and driftWorker paths to match the location of the files in your project if needed.
           // https://drift.simonbinder.eu/web/#prerequisites
           web: DriftWebOptions(
             sqlite3Wasm: Uri.parse('sqlite3.wasm'),
             driftWorker: Uri.parse('drift_worker.js'),
           ),
         ),
       );

  /// A connection keeps being one: it is what tells the streams of queries about writes.
  static QueryExecutor _guarded(QueryExecutor executor) => switch (executor) {
    DatabaseConnection() => executor.interceptWith(WithoutValuesInErrors()),
    _ => executor.interceptWith(WithoutValuesInErrors()),
  };

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'));
}
