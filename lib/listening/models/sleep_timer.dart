import 'package:meta/meta.dart';

/// When the voice is to stop by itself. The sentence it is at is always read to its end.
@immutable
sealed class SleepTimer {
  const SleepTimer();
}

/// After [duration] of listening: the time does not run while paused.
final class SleepAfter extends SleepTimer {
  const SleepAfter(this.duration);

  final Duration duration;

  @override
  bool operator ==(Object other) => other is SleepAfter && other.duration == duration;

  @override
  int get hashCode => duration.hashCode;
}

/// At the end of the chapter that is being read.
final class SleepAtChapterEnd extends SleepTimer {
  const SleepAtChapterEnd();
}
