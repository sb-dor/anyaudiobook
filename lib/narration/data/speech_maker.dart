import 'package:meta/meta.dart';

/// Turns text into sound, one piece at a time.
abstract interface class ISpeechMaker {
  /// Speaks [text] with the [voice] of that number, into a file of its own. Whoever asked deletes
  /// the file. [language] is one of the codes of the voices, or `na` for them to work it out.
  ///
  /// Throws a [SpeechException] when it cannot.
  Future<SpokenAudio> speak(String text, {required int voice, required String language});

  /// Gives back the memory the voices take and deletes the files that are left. Waits for the
  /// piece that is being spoken: it cannot be stopped halfway.
  Future<void> close();
}

/// A piece of speech, in a file.
@immutable
final class SpokenAudio {
  const SpokenAudio({required this.path, required this.length});

  final String path;
  final Duration length;
}

/// Why a piece of text was not spoken.
enum SpeechProblem {
  /// The files of the voices are missing or not whole, or the engine refused them.
  voices,

  /// The engine gave no sound for the text.
  noSound,

  /// The sound could not be written or deleted.
  storage,
}

/// A piece of text could not be spoken. Says nothing about the text, nor where the files are.
final class SpeechException implements Exception {
  const SpeechException(this.problem, {this.osErrorCode});

  final SpeechProblem problem;
  final int? osErrorCode;

  @override
  String toString() => osErrorCode == null
      ? 'SpeechException(${problem.name})'
      : 'SpeechException(${problem.name}, OS error $osErrorCode)';
}
