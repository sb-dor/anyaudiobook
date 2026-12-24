import 'package:api_client/api_client.dart' show ExpectedException;

/// Why the voices did not arrive.
enum VoiceDownloadProblem {
  /// The storage of the device is full.
  noSpace,

  /// The server could not be reached.
  noConnection,

  /// A file arrived wrong twice.
  damaged,

  /// Anything else: the server refused, a file could not be read or written. All there is to do is
  /// to try again.
  other,
}

/// A download of the voices that ended for a [problem] the user can do something about.
final class VoiceDownloadException extends ExpectedException {
  const VoiceDownloadException(this.problem);

  final VoiceDownloadProblem problem;

  @override
  String toString() => 'VoiceDownloadException(${problem.name})';
}
