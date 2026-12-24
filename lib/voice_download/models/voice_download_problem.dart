import 'package:api_client/api_client.dart' show ExpectedException;

/// Why the voices did not arrive.
enum VoiceDownloadProblem {
  /// The storage of the device is full.
  noSpace,

  /// The server could not be reached, or did not give the files.
  noConnection,

  /// A file arrived wrong twice.
  damaged,
}

/// A download of the voices that ended for a [problem] the user can do something about.
final class VoiceDownloadException extends ExpectedException {
  const VoiceDownloadException(this.problem);

  final VoiceDownloadProblem problem;

  @override
  String toString() => 'VoiceDownloadException(${problem.name})';
}
