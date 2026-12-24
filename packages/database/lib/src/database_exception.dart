import 'package:drift/drift.dart';
import 'package:drift/isolate.dart' show DriftRemoteException;

/// A statement the database could not run, or a database it could not open.
///
/// The error of SQLite carries the values of the statement, which here are the text of books and
/// notes, and errors end up in the log and in crash reports. This one keeps only what SQLite says
/// went wrong.
final class DatabaseException implements Exception {
  const DatabaseException(this.summary);

  /// The first line of SQLite's error (its code and message), or the type of any other error.
  final String summary;

  /// SQLite's extended result code (13 for a full disk, 26 for a file that is not a database);
  /// `null` when the error is not SQLite's.
  int? get resultCode => switch (_resultCode.firstMatch(summary)?.group(1)) {
    final String code => int.parse(code),
    null => null,
  };

  static final RegExp _resultCode = RegExp(r'^SqliteException\((\d+)\)');

  @override
  String toString() => 'DatabaseException: $summary';
}

/// Replaces every error of opening and of a statement with a [DatabaseException], before it leaves the database.
final class WithoutValuesInErrors extends QueryInterceptor {
  WithoutValuesInErrors();

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on CancellationException {
      rethrow;
    } on Object catch (error, stackTrace) {
      // SQLite writes the statement and its values on the lines after the first. An error from the
      // database's isolate reads the same.
      final text = '$error';
      final cause = error is DriftRemoteException ? error.remoteCause : error;
      final summary = text.startsWith('SqliteException(')
          ? text.split('\n').first
          : '${cause.runtimeType}';
      Error.throwWithStackTrace(DatabaseException(summary), stackTrace);
    }
  }

  /// The error of a folder that cannot be made names it, and the path holds the user's name.
  @override
  Future<bool> ensureOpen(QueryExecutor executor, QueryExecutorUser user) =>
      _guard(() => executor.ensureOpen(user));

  @override
  Future<void> rollbackTransaction(TransactionExecutor inner) => _guard(() async {
    try {
      await inner.rollback();
    } on Object catch (error) {
      // On a full disk SQLite ends the transaction itself. That is the rollback asked for, and the
      // error that caused it is the one to report.
      if (!'$error'.contains('no transaction is active')) rethrow;
    }
  });

  @override
  Future<void> commitTransaction(TransactionExecutor inner) => _guard(inner.send);

  @override
  Future<void> runBatched(QueryExecutor executor, BatchedStatements statements) =>
      _guard(() => executor.runBatched(statements));

  @override
  Future<void> runCustom(QueryExecutor executor, String statement, List<Object?> args) =>
      _guard(() => executor.runCustom(statement, args));

  @override
  Future<int> runInsert(QueryExecutor executor, String statement, List<Object?> args) =>
      _guard(() => executor.runInsert(statement, args));

  @override
  Future<int> runDelete(QueryExecutor executor, String statement, List<Object?> args) =>
      _guard(() => executor.runDelete(statement, args));

  @override
  Future<int> runUpdate(QueryExecutor executor, String statement, List<Object?> args) =>
      _guard(() => executor.runUpdate(statement, args));

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _guard(() => executor.runSelect(statement, args));
}
