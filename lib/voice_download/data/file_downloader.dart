/// Downloads files that go on arriving while the app is in the background or closed.
abstract interface class IFileDownloader {
  /// Downloads [from] to the file [to], a path with `/` below the app's support folder, and tells
  /// how far it is. The stream closes once the whole file stands there, and stays silent while
  /// paused.
  ///
  /// What arrived of the file before, in this run of the app or an earlier one, is not fetched
  /// again. Cancelling the subscription only stops the telling.
  ///
  /// The stream fails with a [FileDownloadException].
  Stream<FileProgress> download(Uri from, {required String to});

  /// Holds every file on its way until [resume], also over a restart of the app. A [download] asked
  /// for later goes on with all of them.
  Future<void> pause();

  Future<void> resume();

  /// Stops every file on its way and deletes what arrived of it; their streams close.
  Future<void> cancel();
}

/// How far a file is.
final class FileProgress {
  const FileProgress(this.fraction);

  /// From 0 to 1.
  final double fraction;
}

/// A file did not arrive. Names neither the file nor its address.
sealed class FileDownloadException implements Exception {
  const FileDownloadException();
}

/// There is no room for the file.
final class FileDownloadNoSpaceException extends FileDownloadException {
  const FileDownloadNoSpaceException();

  @override
  String toString() => 'FileDownloadNoSpaceException';
}

/// The connection was lost, or could not be made, for longer than the downloader tries again.
final class FileDownloadConnectionException extends FileDownloadException {
  const FileDownloadConnectionException();

  @override
  String toString() => 'FileDownloadConnectionException';
}

/// The server answered, and not with the file.
final class FileDownloadRefusedException extends FileDownloadException {
  const FileDownloadRefusedException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'FileDownloadRefusedException($statusCode)';
}
