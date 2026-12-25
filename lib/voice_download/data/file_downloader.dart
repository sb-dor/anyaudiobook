/// Downloads files that go on arriving while the app is in the background or closed.
abstract interface class IFileDownloader {
  /// Downloads [from], a file of [bytes], to the file [to], a path with `/` below the app's support
  /// folder, and tells how many bytes are here. The stream closes once the whole file stands there,
  /// and after a [stop].
  ///
  /// What arrived of the file before, in this run of the app or an earlier one, is not fetched
  /// again, but for the last few megabytes. Cancelling the subscription only stops the telling.
  ///
  /// The stream fails with a [FileDownloadException], or with the error of the system.
  Stream<int> download(Uri from, {required String to, required int bytes});

  /// Stops every file on its way. What arrived of them stays for the next [download].
  Future<void> stop();

  /// Gives the system all that is still to come: the app leaves the front, and may not run for long.
  void handOver();

  /// Makes sure that what is on its way still is, and asks anew for what is not. The downloader does so
  /// by itself when nothing has been heard for a while; this is for the app coming back to the front.
  void lookAgain();

  /// Whether the device has room for more. The systems do not always say that a full storage was
  /// what stopped a file.
  bool get hasRoom;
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
