import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/models/sleep_countdown.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';

/// What the sleep timer asks for.
enum SleepStep {
  /// Nothing for now.
  wait,

  /// The voice is to pause once the current sentence is over.
  lastSentence,

  /// The voice is past the end already: silence at once, and the timer is over.
  stop,

  /// The voice has stopped as it was told: the timer is over.
  asleep,
}

/// Decides when the sleep timer stops the voice. It gives no orders itself.
final class SleepWatch {
  /// [onDue] is called when the minutes are up: time to [look].
  SleepWatch({required void Function() onDue}) : _countdown = SleepCountdown(onOver: onDue);

  final SleepCountdown _countdown;

  /// Whether the minutes of the timer are up.
  bool get isTimeUp => _countdown.isOver;

  /// Starts anew for [timer]; `null` for none.
  void set(SleepTimer? timer) => _countdown.set(switch (timer) {
    SleepAfter(:final duration) => duration,
    SleepAtChapterEnd() || null => null,
  });

  /// Stops the minutes until something sounds again.
  void hold() => _countdown.hold();

  /// Whether the voice is to stop after [sentence].
  bool isDue(SleepTimer? timer, ListeningBook book, int sentence) => switch (timer) {
    SleepAfter() => isTimeUp,
    SleepAtChapterEnd() => book.endsChapter(sentence),
    null => false,
  };

  /// Looks at the voice, which was at [from] and is at [now], and lets the minutes run or not.
  /// [isTold] tells that it pauses after this sentence already, [jumped] that the listener moved it.
  SleepStep look({
    required SleepTimer? timer,
    required bool isTold,
    required ListeningBook book,
    required NarrationState from,
    required NarrationState now,
    required bool jumped,
  }) {
    if (now.status == NarrationStatus.playing) {
      _countdown.run();
    } else {
      _countdown.hold();
    }
    if (!_isWanted(now)) {
      // At the same sentence it is only held, by the system: it goes on with it later.
      final isHeld = now.sentence == from.sentence && now.status == NarrationStatus.paused;
      return isTold && !isHeld ? SleepStep.asleep : SleepStep.wait;
    }
    if (isTold) return SleepStep.wait;
    final leftChapter =
        !jumped &&
        _isWanted(from) &&
        now.sentence > from.sentence &&
        book.chapterOf(now.sentence) != book.chapterOf(from.sentence);
    // The last sentence could not be spoken, or was over before it was seen.
    if (leftChapter && timer is SleepAtChapterEnd) return SleepStep.stop;
    return isDue(timer, book, now.sentence) ? SleepStep.lastSentence : SleepStep.wait;
  }

  static bool _isWanted(NarrationState state) =>
      state.status == NarrationStatus.playing || state.status == NarrationStatus.preparing;
}
