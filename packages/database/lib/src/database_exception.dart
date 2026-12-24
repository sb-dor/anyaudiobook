import 'package:drift/drift.dart';

/// A statement the database could not run.
///
/// The error of SQLite carries the values of the statement, which here are the text of books and
/// notes, and errors end up in the log and in crash reports. This one keeps only what SQLite says
/// went wrong.
final class DatabaseException implements Exception {
  const DatabaseException(this.summary);

  /// The first line of SQLite's error (its code and message), or the type of any other error.
  final String summary;

  @override
  String toString() => 'DatabaseException: $summary';
}

/// Replaces every error of a statement with a [DatabaseException], before it leaves the database.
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
      final summary = text.startsWith('SqliteException(')
          ? text.split('\n').first
          : '${error.runtimeType}';
      Error.throwWithStackTrace(DatabaseException(summary), stackTrace);
    }
  }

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
