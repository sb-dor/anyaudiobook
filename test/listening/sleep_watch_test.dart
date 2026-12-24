import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/listening/models/sleep_watch.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_listening.dart';

/// Chapters of four sentences: 3 is the last one of the first chapter.
void main() {
  final book = listeningBook(1);
  const chapterEnd = SleepAtChapterEnd();
  const quarter = SleepAfter(Duration(minutes: 15));

  NarrationState playing(int sentence) =>
      NarrationState(sentence: sentence, status: NarrationStatus.playing);
  NarrationState preparing(int sentence) =>
      NarrationState(sentence: sentence, status: NarrationStatus.preparing);
  NarrationState paused(int sentence) =>
      NarrationState(sentence: sentence, status: NarrationStatus.paused);

  SleepStep look(
    SleepWatch watch, {
    required NarrationState from,
    required NarrationState now,
    SleepTimer? timer = chapterEnd,
    bool isTold = false,
    bool jumped = false,
  }) => watch.look(timer: timer, isTold: isTold, book: book, from: from, now: now, jumped: jumped);

  group('at the end of the chapter', () {
    final watch = SleepWatch(onDue: () {});

    test('the last sentence is the last one, whether or not it sounds yet', () {
      expect(look(watch, from: playing(1), now: playing(2)), SleepStep.wait);
      expect(look(watch, from: playing(2), now: preparing(3)), SleepStep.lastSentence);
      expect(look(watch, from: preparing(3), now: playing(3)), SleepStep.lastSentence);
      expect(look(watch, from: paused(3), now: preparing(3)), SleepStep.lastSentence);
    });

    test('nothing is asked for twice, nor while paused or without a timer', () {
      expect(look(watch, from: playing(3), now: playing(3), isTold: true), SleepStep.wait);
      expect(look(watch, from: playing(3), now: paused(3)), SleepStep.wait);
      expect(look(watch, from: playing(3), now: playing(3), timer: null), SleepStep.wait);
    });

    test('the voice that came into the next chapter by itself is stopped, not the listener', () {
      expect(look(watch, from: playing(2), now: playing(4)), SleepStep.stop);
      expect(look(watch, from: playing(2), now: preparing(4), jumped: true), SleepStep.wait);
      expect(look(watch, from: playing(5), now: playing(2)), SleepStep.wait);
    });
  });

  test('the timer is over when the voice has stopped by itself, not when it is held', () {
    final watch = SleepWatch(onDue: () {});
    SleepStep after(NarrationState now, {bool isTold = true}) =>
        look(watch, from: playing(3), now: now, isTold: isTold);

    expect(after(paused(4)), SleepStep.asleep);
    expect(
      after(const NarrationState(sentence: 3, status: NarrationStatus.finished)),
      SleepStep.asleep,
    );
    expect(after(paused(3)), SleepStep.wait);
    expect(after(paused(4), isTold: false), SleepStep.wait);
  });

  test('minutes count only while something sounds, and then the sentence is the last one', () {
    fakeAsync((async) {
      var due = 0;
      final watch = SleepWatch(onDue: () => due++)..set(quarter);
      SleepStep at(NarrationState now) => look(watch, timer: quarter, from: now, now: now);

      expect(at(playing(1)), SleepStep.wait);
      async.elapse(const Duration(minutes: 14));
      expect(at(preparing(1)), SleepStep.wait);
      async.elapse(const Duration(hours: 1));
      expect(at(paused(1)), SleepStep.wait);
      async.elapse(const Duration(hours: 1));
      expect(due, 0);
      expect(at(playing(1)), SleepStep.wait);
      async.elapse(const Duration(minutes: 1));
      expect((due, watch.isTimeUp), (1, true));
      expect(at(playing(1)), SleepStep.lastSentence);
      expect(at(preparing(1)), SleepStep.lastSentence);
      expect(watch.isDue(quarter, book, 1), isTrue);
      expect(watch.isDue(chapterEnd, book, 1), isFalse);

      watch.set(null);
      expect(watch.isTimeUp, isFalse);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('held, it wakes nobody', () {
    fakeAsync((async) {
      final watch = SleepWatch(onDue: () => fail('is held'))..set(quarter);
      look(watch, timer: quarter, from: playing(1), now: playing(1));
      watch.hold();
      expect(async.pendingTimers, isEmpty);
    });
  });
}
