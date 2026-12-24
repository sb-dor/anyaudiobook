import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_narration.dart';

/// Short sentences: 'Sentence 0.', 'Sentence 1.' and so on.
List<String> _short(int count) => [for (var i = 0; i < count; i++) 'Sentence $i.'];

const String _beginning = 'When the evening came and the lamps were lit,';
const String _rest =
    'the whole house went quiet, and nobody spoke of the letter that lay unopened on the table '
    'until the clock in the hall had struck eleven and the last guest had gone home.';
const String _long = '$_beginning $_rest';

/// A narrator with everything around it, on fake time.
class _Rig {
  _Rig(this.async, this.folder) {
    narrator = BookNarrator(
      output: output,
      speechMaker: (voices) {
        final maker = FakeSpeechMaker(voices, folder);
        makers.add(maker);
        return maker;
      },
      activity: activity,
      onError: (error, _) => errors.add(error),
    );
    narrator.states.listen(states.add);
    narrator.lengths.listen(lengths.add);
  }

  final FakeAsync async;
  final Directory folder;
  late final BookNarrator narrator;
  final FakeAudioOutput output = FakeAudioOutput();
  final FakeWorkActivity activity = FakeWorkActivity();
  final List<FakeSpeechMaker> makers = <FakeSpeechMaker>[];
  final List<Object> errors = <Object>[];
  final List<NarrationState> states = <NarrationState>[];
  final List<(int, Duration)> lengths = <(int, Duration)>[];

  FakeSpeechMaker get maker => makers.last;

  List<String> get files => [for (final file in folder.listSync()) file.path.split('/').last];

  /// A book with voices, opened at [at].
  void open(List<String> sentences, {int at = 0}) {
    narrator
      ..useVoices('/voices')
      ..open(sentences: sentences, at: at, voice: 3, language: 'en', speed: 1);
    async.flushMicrotasks();
  }

  void play() {
    narrator.play();
    async.flushMicrotasks();
  }

  void pause() {
    narrator.pause();
    async.flushMicrotasks();
  }

  void jumpTo(int sentence) {
    narrator.jumpTo(sentence);
    async.flushMicrotasks();
  }

  /// Time passes.
  void wait(Duration time) => async.elapse(time);

  /// The quiet after a jump is over.
  void settle() => wait(quietAfterJump);

  void pauseAfterSentence() {
    narrator.pauseAfterSentence();
    async.flushMicrotasks();
  }

  /// The piece being made is ready.
  void finish([Duration length = const Duration(seconds: 10)]) {
    maker.finish(length);
    async.flushMicrotasks();
  }

  void fail() {
    maker.fail();
    async.flushMicrotasks();
  }

  /// Everything the narrator wants is made.
  void finishAll([Duration length = const Duration(seconds: 10)]) {
    while (maker.busy > 0) {
      finish(length);
    }
  }

  /// The piece that sounds ends.
  void end() {
    output.end();
    async.flushMicrotasks();
  }

  void interrupt({required bool playing}) {
    output.interrupt(playing: playing);
    async.flushMicrotasks();
  }

  /// The state now is [sentence] and [status], and the last one told.
  void expectState(int sentence, NarrationStatus status) {
    final state = NarrationState(sentence: sentence, status: status);
    expect(narrator.state, state);
    if (states.isNotEmpty) expect(states.last, state);
  }
}

void main() {
  void narration(String description, void Function(_Rig rig) body) {
    test(description, () {
      final folder = Directory.systemTemp.createTempSync('book_narrator_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      fakeAsync((async) {
        final rig = _Rig(async, folder);
        body(rig);
        async.elapse(quietAfterJump);
        expect(async.pendingTimers, isEmpty);
      });
    });
  }

  group('ready ahead', () {
    narration('a book is opened paused, and nothing is made for it yet', (rig) {
      rig
        ..open(_short(10), at: 4)
        ..expectState(4, NarrationStatus.paused);
      expect(rig.maker.asked, isEmpty);
    });

    narration('playing asks for the sentence, then keeps 3 and 30 seconds ahead, one at a time', (
      rig,
    ) {
      rig
        ..open(_short(20))
        ..play();
      expect(rig.maker.asked, [(text: 'Sentence 0.', voice: 3, language: 'en')]);
      rig
        ..expectState(0, NarrationStatus.preparing)
        ..finish()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.heard, [0]);
      for (var ahead = 1; ahead <= 3; ahead++) {
        expect(rig.maker.busy, 1);
        expect(rig.maker.texts.last, 'Sentence $ahead.');
        rig.finish();
      }
      expect(rig.maker.busy, 0);

      rig
        ..end()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.maker.texts.last, 'Sentence 4.');
      rig.finish();
      expect(rig.maker.busy, 0);
    });

    narration('short sentences: more than 3, until there are 30 seconds', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll(const Duration(seconds: 4));

      // 0 sounds, and 8 of 4 seconds are ahead.
      expect(rig.maker.asked, hasLength(9));
    });

    narration('long sentences: 3, though 2 would be 30 seconds', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll(const Duration(seconds: 20));

      expect(rig.maker.asked, hasLength(4));
    });

    narration('tells the length of every sentence made', (rig) {
      rig
        ..open(_short(2))
        ..play()
        ..finish(const Duration(seconds: 2))
        ..finish(const Duration(seconds: 3));

      expect(rig.lengths, [(0, const Duration(seconds: 2)), (1, const Duration(seconds: 3))]);
    });

    narration('running dry shows preparing, then goes on by itself', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finish()
        ..end()
        ..expectState(1, NarrationStatus.preparing)
        ..finish()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1]);
    });
  });

  group('pause and play', () {
    narration('a pause while preparing shows at once, and what gets ready does not start', (rig) {
      rig
        ..open(_short(5))
        ..play();
      rig.narrator.pause();
      expect(rig.narrator.state.status, NarrationStatus.paused);

      rig
        ..finish()
        ..expectState(0, NarrationStatus.paused);
      expect(rig.output.heard, isEmpty);
      expect(rig.maker.busy, 0);

      rig
        ..play()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.heard, [0]);
      expect(rig.maker.texts, ['Sentence 0.', 'Sentence 1.']);
    });

    narration('playing goes on in the middle of the sentence, and is playing at once', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finishAll()
        ..pause();
      final clears = rig.output.clears;
      rig.narrator.play();

      expect(rig.narrator.state.status, NarrationStatus.playing);
      expect(rig.output.heard, [0]);
      expect(rig.output.clears, clears);
    });

    narration('a call pauses, and its end goes on', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finish()
        ..interrupt(playing: false)
        ..expectState(0, NarrationStatus.paused);
      expect(rig.activity.held, isFalse);
      rig.finish();
      expect(rig.maker.busy, 0);

      rig
        ..interrupt(playing: true)
        ..expectState(0, NarrationStatus.playing);
      expect(rig.maker.busy, 1);
    });

    narration('a pause during a call: its end does not go on', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finish()
        ..interrupt(playing: false);
      final pauses = rig.output.pauses;
      rig.pause();

      expect(rig.output.pauses, pauses + 1);
      rig.expectState(0, NarrationStatus.paused);
    });

    narration('the end of a call plays nothing when the voices are gone', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finish()
        ..interrupt(playing: false);
      rig.narrator.useVoices(null);
      rig
        ..interrupt(playing: true)
        ..expectState(0, NarrationStatus.paused);
      expect(rig.output.isPlaying, isFalse);
    });

    narration('a sentence that ended as the pause came is not said again', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finish()
        ..pause()
        ..end()
        ..expectState(1, NarrationStatus.paused)
        ..finish()
        ..play()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1]);
    });
  });

  group('jumping', () {
    narration('ten jumps while a sentence is made: only the last target is spoken', (rig) {
      rig
        ..open(_short(40))
        ..play();
      for (var i = 1; i <= 10; i++) {
        rig
          ..jumpTo(i * 3)
          ..expectState(i * 3, NarrationStatus.preparing);
      }
      expect(rig.maker.texts, ['Sentence 0.']);

      rig.finish();
      expect(rig.files, isEmpty);
      expect(rig.output.queue, isEmpty);
      expect(rig.maker.texts, ['Sentence 0.', 'Sentence 30.']);

      rig
        ..finish()
        ..settle()
        ..expectState(30, NarrationStatus.playing);
      expect(rig.output.heard, [30]);
    });

    narration('a jump while paused stays paused, and only the target is prepared', (rig) {
      rig
        ..open(_short(20))
        ..jumpTo(7)
        ..expectState(7, NarrationStatus.paused);
      expect(rig.maker.texts, ['Sentence 7.']);
      expect(rig.activity.held, isFalse);

      rig.finish();
      expect(rig.maker.busy, 0);
      expect(rig.output.heard, isEmpty);

      rig
        ..play()
        ..expectState(7, NarrationStatus.playing);
      expect(rig.output.heard, [7]);
    });

    narration('a place outside the book is the nearest one in it', (rig) {
      rig
        ..open(_short(3), at: 9)
        ..expectState(2, NarrationStatus.paused)
        ..jumpTo(-1)
        ..expectState(0, NarrationStatus.paused)
        ..jumpTo(3)
        ..expectState(2, NarrationStatus.paused);
    });

    narration('an empty book does not play', (rig) {
      rig
        ..open(const <String>[])
        ..jumpTo(1)
        ..play()
        ..expectState(0, NarrationStatus.paused);
      expect(rig.output.isPlaying, isFalse);
    });

    narration('a sentence that is ready is not made again, forwards and back', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(2)
        ..settle()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 2]);
      expect(rig.maker.texts.last, 'Sentence 4.');

      rig
        ..finishAll()
        ..jumpTo(1)
        ..settle()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.maker.busy, 0);
      expect(rig.output.queue, [1, 2, 3, 4, 5]);
    });
  });

  group('quick jumps', () {
    for (final gap in [60, 200, 250]) {
      narration(
        'ten taps on next, $gap ms apart, with every sentence ready: only the last is heard',
        (rig) {
          rig
            ..open(_short(40))
            ..play()
            ..finishAll();
          for (var i = 1; i <= 10; i++) {
            rig
              ..jumpTo(i)
              ..finishAll()
              ..expectState(i, NarrationStatus.preparing)
              ..wait(Duration(milliseconds: gap));
          }
          rig
            ..settle()
            ..expectState(10, NarrationStatus.playing);
          expect(rig.output.heard, [0, 10]);
        },
      );
    }

    narration('a single one: silent at once, and the target is heard after 300 ms', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1);
      expect(rig.output.queue, isEmpty);

      rig
        ..wait(const Duration(milliseconds: 299))
        ..expectState(1, NarrationStatus.preparing);
      expect(rig.output.queue, isEmpty);

      rig
        ..wait(const Duration(milliseconds: 1))
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1]);
    });

    narration('the target is made meanwhile, and what follows it, each once and whole', (rig) {
      rig
        ..open(['First.', 'Second.', _long, _long, 'Last.'])
        ..play()
        ..finish()
        ..finish()
        ..jumpTo(1)
        ..finish() // thrown away, and wanted again
        ..finish()
        ..finish();
      expect(rig.maker.texts, ['First.', 'Second.', _long, _long, _long, 'Last.']);
      expect(rig.output.heard, [0]);

      rig.settle();
      expect(rig.output.heard, [0, 1]);
      expect(rig.output.queue, [1, 2, 3]);
      rig.finish();
      expect(rig.maker.busy, 0);
    });

    narration('a target that is not ready begins with its short beginning', (rig) {
      rig
        ..open(['First.', 'Second.', _long])
        ..play()
        ..finish()
        ..jumpTo(2)
        ..finish();
      expect(rig.maker.texts.last, _beginning);

      rig
        ..finish()
        ..finish()
        ..settle();
      expect(rig.maker.texts.skip(2), [_beginning, _rest]);
      expect(rig.output.queue, [2, 2]);
    });

    narration('three after it fail meanwhile: the ready target is heard first', (rig) {
      rig
        ..open(_short(20), at: 4)
        ..play()
        ..finish()
        ..finish()
        ..finish() // 5 and 6 are ready, 7 is being made
        ..jumpTo(5)
        ..fail()
        ..fail()
        ..fail()
        ..fail()
        ..expectState(5, NarrationStatus.preparing);
      expect(rig.maker.busy, 0);

      rig
        ..settle()
        ..expectState(5, NarrationStatus.playing)
        ..end()
        ..expectState(6, NarrationStatus.playing)
        ..end()
        ..expectState(7, NarrationStatus.failed);
      expect(rig.output.heard, [4, 5, 6]);
    });

    narration('a pause meanwhile stays silent; play then does not wait', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1)
        ..pause()
        ..settle()
        ..expectState(1, NarrationStatus.paused);
      expect(rig.output.heard, [0]);

      rig
        ..play()
        ..jumpTo(2)
        ..pause()
        ..play()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1, 2]);
    });

    narration('a call that comes and goes meanwhile does not shorten it', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1)
        ..interrupt(playing: false)
        ..expectState(1, NarrationStatus.paused)
        ..interrupt(playing: true)
        ..expectState(1, NarrationStatus.preparing);
      expect(rig.output.heard, [0]);

      rig
        ..settle()
        ..expectState(1, NarrationStatus.playing);
    });

    narration('another voice meanwhile: the target is heard in it, after the same time', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1)
        ..wait(const Duration(milliseconds: 200))
        ..finishAll();
      rig.narrator.setVoice(5);
      rig.async.flushMicrotasks();
      rig.finish();
      expect(rig.maker.asked.where((piece) => piece.voice == 5).first.text, 'Sentence 1.');
      expect(rig.output.heard, [0]);

      rig
        ..wait(const Duration(milliseconds: 100))
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1]);
    });

    narration('other voices meanwhile, or another language: the same', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1);
      rig.narrator.useVoices('/other');
      rig.async.flushMicrotasks();
      rig.makers.first.finish(); // of the old ones, too late
      rig.async.flushMicrotasks();
      rig
        ..finish()
        ..expectState(1, NarrationStatus.preparing);
      rig.narrator.setLanguage('ru');
      rig.async.flushMicrotasks();
      rig
        ..finish()
        ..finish();
      expect(rig.output.heard, [0]);

      rig
        ..settle()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.maker.asked[2], (text: 'Sentence 1.', voice: 3, language: 'ru'));
    });

    narration('the voices taken away meanwhile: paused, and nothing sounds', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1);
      rig.narrator.useVoices(null);
      rig
        ..settle()
        ..expectState(1, NarrationStatus.paused);
      expect(rig.output.heard, [0]);
    });

    narration('another book meanwhile: paused in it, and play does not wait', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1)
        ..open(['Another book.']);
      expect(rig.async.pendingTimers, isEmpty);

      rig
        ..expectState(0, NarrationStatus.paused)
        ..play()
        ..finishAll()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.heard, [0, 0]);
    });

    narration('closed meanwhile: nothing sounds, and no timer is left', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..jumpTo(1);
      unawaited(rig.narrator.close());
      expect(rig.async.pendingTimers, isEmpty);
      rig.settle();
      expect(rig.output.heard, [0]);
    });
  });

  group('the short beginning', () {
    narration('nothing ready: the beginning is made first, then the rest, as one sentence', (rig) {
      rig
        ..open([_long, 'Next.'])
        ..play();
      expect(rig.maker.texts, [_beginning]);

      rig
        ..finish(const Duration(seconds: 3))
        ..expectState(0, NarrationStatus.playing);
      expect(rig.maker.texts, [_beginning, _rest]);
      expect(rig.lengths, isEmpty);

      rig.finish(const Duration(seconds: 9));
      expect(rig.output.queue, [0, 0]);
      expect(rig.lengths, [(0, const Duration(seconds: 12))]);

      rig
        ..end()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.heard, [0]);
    });

    narration('the beginning ends before the rest is there: preparing, the same sentence', (rig) {
      rig
        ..open([_long, 'Next.'])
        ..play()
        ..finish()
        ..end()
        ..expectState(0, NarrationStatus.preparing)
        ..finish()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.heard, [0]);
    });

    narration('a sentence made ahead is never cut', (rig) {
      rig
        ..open(['First.', _long, 'Next.'])
        ..play()
        ..finish();
      expect(rig.maker.texts, ['First.', _long]);

      rig
        ..finish()
        ..jumpTo(1)
        ..settle();
      expect(rig.output.heard, [0, 1]);
      expect(rig.maker.texts, ['First.', _long, 'Next.']);
    });

    narration('a sentence prepared while paused is not cut either', (rig) {
      rig
        ..open(['First.', _long])
        ..jumpTo(1)
        ..finish()
        ..play();

      expect(rig.maker.texts, [_long]);
      expect(rig.output.heard, [1]);
    });
  });

  group('voices, language, speed', () {
    narration('without voices play does nothing', (rig) {
      rig.narrator
        ..open(sentences: _short(3), at: 0, voice: 0, language: 'na', speed: 1)
        ..play();
      rig.async.flushMicrotasks();

      rig.expectState(0, NarrationStatus.paused);
      expect(rig.makers, isEmpty);
      expect(rig.output.isPlaying, isFalse);
    });

    narration('voices taken away while playing: paused, closed, nothing left', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finish();
      rig.narrator.useVoices(null);
      rig.async.flushMicrotasks();

      rig.expectState(0, NarrationStatus.paused);
      expect(rig.maker.closed, isTrue);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.output.queue, isEmpty);
      expect(rig.files, isEmpty);
      expect(rig.activity.held, isFalse);

      rig
        ..play()
        ..expectState(0, NarrationStatus.paused);
    });

    narration('other voices: a new speech maker, and the old one is closed', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finishAll();
      rig.narrator.useVoices('/voices');
      expect(rig.makers, hasLength(1));

      rig.narrator.useVoices('/other');
      rig.async.flushMicrotasks();
      expect(rig.makers, hasLength(2));
      expect(rig.makers.first.closed, isTrue);
      expect(rig.maker.voices, '/other');
      expect(rig.maker.texts, ['Sentence 0.']);
      rig.expectState(0, NarrationStatus.preparing);
    });

    narration('another voice says the current sentence again', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..end();
      rig.narrator.setVoice(5);
      rig.async.flushMicrotasks();

      rig.expectState(1, NarrationStatus.preparing);
      expect(rig.output.queue, isEmpty);
      // The one being made in the old voice is thrown away.
      rig.finish();
      expect(rig.files, isEmpty);
      expect(rig.maker.asked.last, (text: 'Sentence 1.', voice: 5, language: 'en'));

      rig.finish();
      expect(rig.output.heard, [0, 1, 1]);
    });

    narration('another language does the same; the same voice and language do nothing', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll();
      rig.narrator
        ..setVoice(3)
        ..setLanguage('en');
      rig.async.flushMicrotasks();
      expect(rig.maker.busy, 0);

      rig.narrator.setLanguage('ru');
      rig.async.flushMicrotasks();
      expect(rig.maker.asked.last, (text: 'Sentence 0.', voice: 3, language: 'ru'));
    });

    narration('another speed makes nothing again', (rig) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll();
      rig.narrator.setSpeed(1.5);
      rig.async.flushMicrotasks();

      expect(rig.output.speed, 1.5);
      expect(rig.maker.asked, hasLength(4));
      rig.expectState(0, NarrationStatus.playing);
    });
  });

  group('failures', () {
    narration('a sentence that fails is skipped', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finish()
        ..fail()
        ..finish();
      expect(rig.maker.texts.last, 'Sentence 3.');
      expect(rig.errors, hasLength(1));

      rig
        ..end()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 2]);
    });

    narration('three in a row: failed, and play tries again from the first of them', (rig) {
      rig
        ..open(_short(10), at: 4)
        ..play()
        ..fail()
        ..fail()
        ..expectState(6, NarrationStatus.preparing)
        ..fail()
        ..expectState(4, NarrationStatus.failed);
      expect(rig.maker.busy, 0);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.activity.held, isFalse);

      rig
        ..play()
        ..expectState(4, NarrationStatus.preparing);
      expect(rig.maker.texts.last, 'Sentence 4.');
      rig
        ..finish()
        ..expectState(4, NarrationStatus.playing);
    });

    narration('three in a row ahead of the voice: what is ready is heard first', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finish()
        ..fail()
        ..fail()
        ..fail()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.maker.busy, 0);

      rig
        ..end()
        ..expectState(1, NarrationStatus.failed);
    });

    narration('one that works in between starts the count again', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..fail()
        ..fail()
        ..finish()
        ..fail()
        ..fail();

      expect(rig.maker.busy, 1);
      rig.expectState(2, NarrationStatus.playing);
    });

    narration('the rest of a sentence fails: the next one follows', (rig) {
      rig
        ..open([_long, 'Next.'])
        ..play()
        ..finish()
        ..fail()
        ..finish()
        ..end()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1]);
    });

    narration('nothing to the end of the book could be spoken: failed, not finished', (rig) {
      rig
        ..open(_short(10), at: 8)
        ..play()
        ..fail()
        ..fail()
        ..expectState(8, NarrationStatus.failed);
    });

    narration('only the last sentence fails: finished', (rig) {
      rig
        ..open(_short(2))
        ..play()
        ..finish()
        ..fail()
        ..end()
        ..expectState(1, NarrationStatus.finished);
    });

    narration('sound that cannot be given to the output: failed, and play makes it again', (rig) {
      rig
        ..open(_short(10))
        ..play();
      rig.output.addError = const FileSystemException('gone');
      rig
        ..finish()
        ..expectState(0, NarrationStatus.failed);
      expect(rig.errors, hasLength(1));
      expect(rig.files, isEmpty);

      rig.output.addError = null;
      rig
        ..play()
        ..finishAll()
        ..expectState(0, NarrationStatus.playing);
      // The next one was being made already.
      expect(rig.maker.texts.take(3), ['Sentence 0.', 'Sentence 1.', 'Sentence 0.']);
    });

    narration('the player refuses the last sentence: finished, and play starts from the top', (
      rig,
    ) {
      rig.output.refused.add(1);
      rig
        ..open(_short(2))
        ..play()
        ..finishAll()
        ..end()
        ..expectState(1, NarrationStatus.finished)
        ..play()
        ..expectState(0, NarrationStatus.playing);
    });

    narration('the player refuses every file: failed where the row began, and play tries again', (
      rig,
    ) {
      rig.output.refused.addAll([for (var i = 0; i < 20; i++) i]);
      rig
        ..open(_short(20), at: 4)
        ..play()
        ..finishAll()
        ..expectState(4, NarrationStatus.failed);
      expect(rig.output.heard, isEmpty);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.states.map((state) => state.sentence), everyElement(lessThanOrEqualTo(6)));
      expect(rig.maker.texts.toSet(), hasLength(lessThanOrEqualTo(4)));

      rig.output.refused.clear();
      final asked = rig.maker.asked.length;
      rig
        ..play()
        ..finishAll()
        ..expectState(4, NarrationStatus.playing);
      // A file that was refused is made again.
      expect(rig.maker.texts.skip(asked).take(3), ['Sentence 4.', 'Sentence 5.', 'Sentence 6.']);
      expect(rig.output.heard, [4]);
    });

    narration('the player refuses everything that was ready: failed at the first of it', (rig) {
      rig.output.refused.addAll([1, 2, 3]);
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..end()
        ..expectState(1, NarrationStatus.failed);
      expect(rig.output.heard, [0]);
    });

    narration('three refused before one that is ready: failed too, and silent', (rig) {
      rig.output.refused.addAll([1, 2, 3]);
      rig
        ..open(_short(20))
        ..play()
        ..finishAll(const Duration(seconds: 4))
        ..end()
        ..expectState(1, NarrationStatus.failed);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.output.queue, isEmpty);
    });

    narration('the player moves at none of three: failed at the first, and play tries that again', (
      rig,
    ) {
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..end()
        ..end()
        ..end()
        ..expectState(3, NarrationStatus.playing);
      rig.output.getStuck(1);
      rig.async.flushMicrotasks();
      rig.expectState(1, NarrationStatus.failed);
      expect(rig.activity.held, isFalse);

      rig.output.heard.clear();
      rig
        ..play()
        ..finishAll()
        ..expectState(1, NarrationStatus.playing)
        ..end();
      expect(rig.output.heard, [1, 2]);
    });

    narration('two refused, then one that sounds: it goes on, and the count starts again', (rig) {
      rig.output.refused.addAll([1, 2, 4, 5]);
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..end()
        ..expectState(3, NarrationStatus.playing)
        ..finishAll()
        ..end()
        ..expectState(6, NarrationStatus.playing);
      expect(rig.output.heard, [0, 3, 6]);
    });

    narration('a refused file between two that could not be made: three in a row', (rig) {
      rig.output.refused.add(2);
      rig
        ..open(_short(20))
        ..play()
        ..finish()
        ..fail()
        ..finish()
        ..fail()
        ..finishAll()
        ..end()
        ..expectState(1, NarrationStatus.failed);
      expect(rig.output.isPlaying, isFalse);
    });

    narration('refused as soon as it is given: skipped, and three in a row are failed', (rig) {
      rig
        ..open(_short(20))
        ..play();
      rig.output.addError = const SpeechException(SpeechProblem.playback);
      rig
        ..finish()
        ..expectState(1, NarrationStatus.preparing)
        ..finish()
        ..expectState(2, NarrationStatus.preparing)
        ..finish()
        ..expectState(0, NarrationStatus.failed);
      expect(rig.errors, hasLength(3));

      rig.output.addError = null;
      rig
        ..play()
        ..finishAll()
        ..expectState(0, NarrationStatus.playing);
    });

    narration('another failure than a refused file: failed at that sentence, not one further', (
      rig,
    ) {
      rig
        ..open(_short(20), at: 4)
        ..play();
      rig.output.addError = const FileSystemException('interrupted');
      rig
        ..finish()
        ..expectState(4, NarrationStatus.failed);
      expect(rig.states.map((state) => state.sentence), everyElement(4));
    });

    narration('one refused as soon as it is given: the next one is heard', (rig) {
      rig
        ..open(_short(20))
        ..play();
      rig.output.addError = const SpeechException(SpeechProblem.playback);
      rig.finish();
      rig.output.addError = null;
      rig
        ..finishAll()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [1]);
    });

    narration('refused while paused: stays there, and play makes it again', (rig) {
      rig.output.addError = const SpeechException(SpeechProblem.playback);
      rig
        ..open(_short(20))
        ..jumpTo(3)
        ..finish()
        ..settle()
        ..expectState(3, NarrationStatus.paused);
      expect(rig.maker.busy, 0);

      rig.output.addError = null;
      rig
        ..play()
        ..finish()
        ..expectState(3, NarrationStatus.playing);
      expect(rig.maker.texts.take(2), ['Sentence 3.', 'Sentence 3.']);
      expect(rig.output.heard, [3]);
    });

    narration('the beginning of a sentence refused: its rest is thrown away', (rig) {
      rig.output.refused.add(0);
      rig
        ..open([_long, 'Next.'])
        ..play()
        ..finish()
        ..expectState(1, NarrationStatus.preparing);
      expect(rig.maker.texts, [_beginning, _rest]);
      rig.finish();
      expect(rig.files, isEmpty);
      rig
        ..finish()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.output.heard, [1]);
    });

    narration('the player refuses one in the middle: the one after it follows', (rig) {
      rig.output.refused.add(1);
      rig
        ..open(_short(20))
        ..play()
        ..finishAll()
        ..end()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 2]);
    });

    narration('a sentence that fails while paused is tried again by play', (rig) {
      rig
        ..open(_short(10))
        ..jumpTo(3)
        ..fail()
        ..expectState(3, NarrationStatus.paused);
      expect(rig.maker.busy, 0);

      rig.play();
      expect(rig.maker.texts, ['Sentence 3.', 'Sentence 3.']);
    });
  });

  group('the end', () {
    narration('the last sentence ends: finished, and play starts from the top', (rig) {
      rig
        ..open(_short(2), at: 1)
        ..play()
        ..finish()
        ..end()
        ..expectState(1, NarrationStatus.finished);
      expect(rig.output.isPlaying, isFalse);

      rig
        ..play()
        ..expectState(0, NarrationStatus.preparing)
        ..finish()
        ..expectState(0, NarrationStatus.playing);
    });

    narration('a pause after the sentence: paused at the next, which is not made again', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll()
        ..pauseAfterSentence()
        ..expectState(0, NarrationStatus.playing)
        ..end()
        ..expectState(1, NarrationStatus.paused);
      expect(rig.output.heard, [0]);
      expect(rig.output.isPlaying, isFalse);

      rig
        ..play()
        ..expectState(1, NarrationStatus.playing);
      expect(rig.maker.texts.last, 'Sentence 4.');
    });

    narration('a pause after a sentence whose rest is still made: the rest is heard', (rig) {
      rig
        ..open([_long, 'Next.'])
        ..play()
        ..finish()
        ..pauseAfterSentence()
        ..end()
        ..expectState(0, NarrationStatus.preparing)
        ..finish()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.maker.busy, 0);

      rig
        ..end()
        ..expectState(1, NarrationStatus.paused);
    });

    narration('a pause after the last sentence: finished', (rig) {
      rig
        ..open(_short(2), at: 1)
        ..play()
        ..finish()
        ..pauseAfterSentence()
        ..end()
        ..expectState(1, NarrationStatus.finished);
    });

    narration('a call in between does not lose the pause after the sentence', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll()
        ..pauseAfterSentence()
        ..interrupt(playing: false)
        ..interrupt(playing: true)
        ..expectState(0, NarrationStatus.playing)
        ..end()
        ..expectState(1, NarrationStatus.paused);
    });

    narration('playing again by hand takes back the pause after the sentence', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll()
        ..pauseAfterSentence()
        ..interrupt(playing: false)
        ..play()
        ..end()
        ..expectState(1, NarrationStatus.playing);
    });

    narration('the next sentence starts just before the pause: it is said once, then the pause', (
      rig,
    ) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll();
      rig.narrator.pauseAfterSentence();
      rig.output.dropsTooLate(1);
      rig.async.flushMicrotasks();
      expect(rig.output.queue, [1]);

      rig
        ..end()
        ..expectState(2, NarrationStatus.paused);
    });

    for (final (what, change) in <(String, void Function(BookNarrator))>[
      ('voice', (narrator) => narrator.setVoice(5)),
      ('language', (narrator) => narrator.setLanguage('ru')),
      ('speed', (narrator) => narrator.setSpeed(1.5)),
      ('folder of voices', (narrator) => narrator.useVoices('/other')),
    ]) {
      narration('another $what does not lose the pause after the sentence', (rig) {
        rig
          ..open(_short(10))
          ..play()
          ..finishAll()
          ..pauseAfterSentence();
        change(rig.narrator);
        rig.async.flushMicrotasks();
        rig.finishAll();
        rig.async.flushMicrotasks();
        rig
          ..expectState(0, NarrationStatus.playing)
          ..end()
          ..expectState(1, NarrationStatus.paused);
      });
    }

    narration('a jump takes back the pause after the sentence', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll()
        ..pauseAfterSentence()
        ..jumpTo(2)
        ..settle()
        ..end()
        ..expectState(3, NarrationStatus.playing);
    });
  });

  group('a pause after a sentence that does not sound yet', () {
    for (final milliseconds in [0, 100, 350, 500]) {
      final slow = Duration(milliseconds: milliseconds);

      /// With 4 and what follows it ready and paused, in an output that needs [slow] to start.
      void starting(String description, void Function(_Rig rig) body) {
        narration('$description, after $milliseconds ms', (rig) {
          rig
            ..open(_short(20), at: 4)
            ..play()
            ..finishAll()
            ..pause();
          rig.output
            ..heard.clear()
            ..timeToStart = slow;
          body(rig);
        });
      }

      /// The sentence sounds and ends.
      void hear(_Rig rig) {
        rig
          ..wait(slow)
          ..end();
      }

      starting('ordered right after play: it is read, then paused at the next', (rig) {
        rig
          ..jumpTo(4)
          ..settle()
          ..finishAll();
        rig.narrator
          ..play()
          ..pauseAfterSentence();
        rig.async.flushMicrotasks();
        expect(rig.narrator.state.status, NarrationStatus.playing);

        hear(rig);
        expect(rig.output.heard, [4]);
        rig.expectState(5, NarrationStatus.paused);
        expect(rig.output.isPlaying, isFalse);
      });

      starting('ordered right after play, and not made yet: the same', (rig) {
        rig.narrator
          ..jumpTo(12)
          ..play()
          ..pauseAfterSentence();
        rig.finishAll();
        hear(rig);
        expect(rig.output.heard, [12]);
        rig.expectState(13, NarrationStatus.paused);
      });

      starting('ordered right after a jump: the target is read, then paused', (rig) {
        rig.play();
        rig.narrator
          ..jumpTo(8)
          ..pauseAfterSentence();
        rig
          ..finishAll()
          ..expectState(8, NarrationStatus.preparing)
          ..settle();
        hear(rig);
        expect(rig.output.heard.last, 8);
        rig.expectState(9, NarrationStatus.paused);
      });

      starting('a call comes before it sounds: it is read after the call, then paused', (rig) {
        rig
          ..jumpTo(4)
          ..settle()
          ..play()
          ..pauseAfterSentence()
          ..interrupt(playing: false)
          ..wait(const Duration(minutes: 1))
          ..interrupt(playing: true);
        hear(rig);
        expect(rig.output.heard.last, 4);
        rig.expectState(5, NarrationStatus.paused);
      });

      starting('play again before it sounds: everything is read, and nothing twice', (rig) {
        rig
          ..jumpTo(4)
          ..settle()
          ..play()
          ..pauseAfterSentence()
          ..play()
          ..finishAll();
        rig.output.heard.clear();
        hear(rig);
        rig
          ..end()
          ..expectState(6, NarrationStatus.playing);
        expect(rig.output.heard.toSet(), hasLength(rig.output.heard.length));
        expect(rig.output.heard.last, 6);
      });
    }

    narration('it cannot be made: it counts as read', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..pauseAfterSentence()
        ..fail()
        ..expectState(1, NarrationStatus.paused);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.maker.busy, 0);
    });

    narration('the player refuses it: it counts as read', (rig) {
      rig.output.refused.add(4);
      rig
        ..open(_short(10), at: 4)
        ..play()
        ..pauseAfterSentence()
        ..finish()
        ..expectState(5, NarrationStatus.paused);
      expect(rig.output.heard, isEmpty);
    });

    narration('the player refuses it, and has begun the next: paused there at once', (rig) {
      rig.output.timeToStart = const Duration(milliseconds: 100);
      rig
        ..open(_short(10), at: 4)
        ..play()
        ..finishAll()
        ..pauseAfterSentence();
      rig.output.dropsTooLate(5);
      rig.async.flushMicrotasks();
      rig.expectState(5, NarrationStatus.paused);
      expect(rig.output.isPlaying, isFalse);

      rig
        ..play()
        ..wait(const Duration(milliseconds: 100))
        ..expectState(5, NarrationStatus.playing);
    });

    narration('the last one cannot be made: it counts as read, so finished', (rig) {
      rig
        ..open(_short(2), at: 1)
        ..play()
        ..pauseAfterSentence()
        ..fail()
        ..expectState(1, NarrationStatus.finished);
    });

    narration('the last one is read: finished', (rig) {
      rig
        ..open(_short(2), at: 1)
        ..play()
        ..pauseAfterSentence()
        ..finish()
        ..expectState(1, NarrationStatus.playing)
        ..end()
        ..expectState(1, NarrationStatus.finished);
    });

    for (final (what, change) in <(String, void Function(BookNarrator))>[
      ('voice', (narrator) => narrator.setVoice(5)),
      ('language', (narrator) => narrator.setLanguage('ru')),
      ('speed', (narrator) => narrator.setSpeed(1.5)),
      ('folder of voices', (narrator) => narrator.useVoices('/other')),
    ]) {
      narration('another $what: it is read, then paused', (rig) {
        rig.output.timeToStart = const Duration(milliseconds: 350);
        rig
          ..open(_short(10))
          ..play()
          ..finishAll()
          ..pauseAfterSentence();
        change(rig.narrator);
        rig
          ..async.flushMicrotasks()
          ..finishAll()
          ..wait(const Duration(milliseconds: 350))
          ..end()
          ..expectState(1, NarrationStatus.paused);
        expect(rig.output.heard, [0]);
      });
    }

    for (final (what, forget) in <(String, void Function(_Rig))>[
      ('a jump', (rig) => rig.jumpTo(3)),
      ('a pause', (rig) => rig.pause()),
      (
        'a pause during a call',
        (rig) {
          rig
            ..interrupt(playing: false)
            ..pause();
        },
      ),
      ('another book', (rig) => rig.open(_short(12), at: 3)),
      ('play during a call', (rig) => rig.interrupt(playing: false)),
    ]) {
      narration('$what forgets it', (rig) {
        rig
          ..open(_short(10), at: 3)
          ..play()
          ..pauseAfterSentence();
        forget(rig);
        rig
          ..play()
          ..settle()
          ..finishAll()
          ..end()
          ..expectState(4, NarrationStatus.playing);
      });
    }

    narration('ordered while paused: nothing', (rig) {
      rig
        ..open(_short(10))
        ..pauseAfterSentence()
        ..expectState(0, NarrationStatus.paused)
        ..play()
        ..finishAll()
        ..end()
        ..expectState(1, NarrationStatus.playing);
    });
  });

  group('play takes back the pause after the sentence', () {
    narration('while it sounds: nothing stops, and nothing is read or made twice', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll();
      final pauses = rig.output.pauses;
      final clears = rig.output.clears;
      rig
        ..pauseAfterSentence()
        ..play()
        ..expectState(0, NarrationStatus.playing);
      expect(rig.output.queue, [0, 1, 2, 3]);
      rig
        ..end()
        ..end()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1, 2]);
      expect((rig.output.pauses, rig.output.clears), (pauses, clears));
      expect(rig.maker.texts.toSet(), hasLength(rig.maker.texts.length));
    });

    narration('while the last of the book sounds: finished', (rig) {
      rig
        ..open(_short(2), at: 1)
        ..play()
        ..finish()
        ..pauseAfterSentence()
        ..play()
        ..end()
        ..expectState(1, NarrationStatus.finished);
    });

    narration('just as the next one starts, which could not be dropped: it is read once', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll();
      rig.narrator.pauseAfterSentence();
      rig.narrator.play();
      rig.output.dropsTooLate(1);
      rig.async.flushMicrotasks();
      expect(rig.output.queue, [1, 2, 3]);
      rig
        ..end()
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 1, 2]);
    });
  });

  group('what it leaves behind', () {
    narration('the sound of the last 5 sentences is kept, the rest is deleted', (rig) {
      rig
        ..open(_short(30))
        ..play()
        ..finishAll();
      for (var i = 0; i < 9; i++) {
        rig
          ..end()
          ..finishAll();
      }

      rig.expectState(9, NarrationStatus.playing);
      // 4 to 8 behind, 9, and 10 to 12 ahead.
      expect(rig.files, hasLength(9));
    });

    narration('jumping about does not pile up files', (rig) {
      rig
        ..open(_short(1000))
        ..play();
      for (var i = 0; i < 20; i++) {
        rig
          ..finishAll()
          ..jumpTo(i * 50 % 700);
      }
      rig.finishAll();

      expect(rig.files.length, lessThanOrEqualTo(4));
    });

    narration('the system is asked to let the work go on only while there is some', (rig) {
      rig.open(_short(20));
      expect(rig.activity.held, isFalse);

      rig.play();
      expect(rig.activity.held, isTrue);
      rig.finishAll();
      expect(rig.activity.held, isFalse);

      rig.end();
      expect(rig.activity.held, isTrue);
      rig.pause();
      expect(rig.activity.held, isFalse);
    });

    test('close stops the sound, deletes the files and ends the streams', () async {
      final folder = Directory.systemTemp.createTempSync('book_narrator_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      final output = FakeAudioOutput();
      final activity = FakeWorkActivity();
      final makers = <FakeSpeechMaker>[];
      final narrator = BookNarrator(
        output: output,
        speechMaker: (voices) {
          makers.add(FakeSpeechMaker(voices, folder));
          return makers.last;
        },
        activity: activity,
        onError: (error, _) => fail('$error'),
      );
      final done = [narrator.states.drain<void>(), narrator.lengths.drain<void>()].wait;
      narrator
        ..useVoices('/voices')
        ..open(sentences: _short(5), at: 0, voice: 0, language: 'en', speed: 1)
        ..play();
      final maker = makers.single..finish();
      await pumpEventQueue();
      expect(folder.listSync(), hasLength(1));

      await narrator.close();
      await done;
      expect(output.isPlaying, isFalse);
      expect(output.queue, isEmpty);
      expect(output.isListenedTo, isFalse);
      expect(maker.closed, isTrue);
      expect(activity.held, isFalse);
      expect(folder.listSync(), isEmpty);

      // The sentence that was being made is deleted too.
      maker.finish();
      await pumpEventQueue();
      expect(folder.listSync(), isEmpty);
      await narrator.close();
    });

    narration('a command after close does nothing', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..finishAll();
      unawaited(rig.narrator.close());
      final state = rig.narrator.state;
      final (clears, pauses) = (rig.output.clears, rig.output.pauses);

      for (var i = 0; i < 2; i++) {
        rig.narrator
          ..useVoices('/other')
          ..open(sentences: _short(3), at: 2, voice: 1, language: 'ru', speed: 2)
          ..play()
          ..jumpTo(2)
          ..setVoice(7)
          ..setLanguage('fr')
          ..setSpeed(2)
          ..pauseAfterSentence()
          ..pause()
          ..useVoices(null);
        rig.async.flushMicrotasks(); // the second time, close is over
      }

      expect(rig.narrator.state, state);
      expect(rig.makers, hasLength(1));
      expect(rig.maker.busy, 0);
      expect((rig.output.clears, rig.output.pauses), (clears, pauses));
      expect(rig.output.speed, 1);
      expect(rig.output.isPlaying, isFalse);
      expect(rig.errors, isEmpty);
    });

    narration('close completes when the speech maker fails to, and tells of it', (rig) {
      rig.open(_short(5));
      rig.maker.closeError = const FormatException('stuck');
      var closed = false;
      unawaited(rig.narrator.close().then((_) => closed = true));
      rig.async.flushMicrotasks();

      expect(closed, isTrue);
      expect(rig.errors, [isA<FormatException>()]);
    });

    test('an error says nothing about the text', () {
      expect('${const SpeechException(SpeechProblem.noSound)}', 'SpeechException(noSound)');
      expect(
        '${const SpeechException(SpeechProblem.storage, osErrorCode: 28)}',
        'SpeechException(storage, OS error 28)',
      );
    });
  });
}
