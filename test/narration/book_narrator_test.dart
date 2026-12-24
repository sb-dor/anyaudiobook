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
        async.flushMicrotasks();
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
        ..expectState(2, NarrationStatus.playing);
      expect(rig.output.heard, [0, 2]);
      expect(rig.maker.texts.last, 'Sentence 4.');

      rig
        ..finishAll()
        ..jumpTo(1)
        ..expectState(1, NarrationStatus.playing);
      expect(rig.maker.busy, 0);
      expect(rig.output.queue, [1, 2, 3, 4, 5]);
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
        ..jumpTo(1);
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

    narration('a pause after the sentence while none sounds yet: paused at once', (rig) {
      rig
        ..open(_short(5))
        ..play()
        ..pauseAfterSentence()
        ..expectState(0, NarrationStatus.paused)
        ..finish();
      expect(rig.output.heard, isEmpty);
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

    narration('a jump takes back the pause after the sentence', (rig) {
      rig
        ..open(_short(10))
        ..play()
        ..finishAll()
        ..pauseAfterSentence()
        ..jumpTo(2)
        ..end()
        ..expectState(3, NarrationStatus.playing);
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

    test('an error says nothing about the text', () {
      expect('${const SpeechException(SpeechProblem.noSound)}', 'SpeechException(noSound)');
      expect(
        '${const SpeechException(SpeechProblem.storage, osErrorCode: 28)}',
        'SpeechException(storage, OS error 28)',
      );
    });
  });
}
