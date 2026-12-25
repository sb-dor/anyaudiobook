import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

import '../helpers/fake_audio_player.dart';
import '../helpers/fake_listening.dart';
import '../helpers/fake_narration.dart';

const Duration _minute = Duration(minutes: 1);
const SleepTimer _quarter = SleepAfter(Duration(minutes: 15));
const SleepTimer _chapter = SleepAtChapterEnd();

/// The bloc with the real narrator, between a voice and a player that do what the test says. The
/// chapters have four sentences: the first one ends with sentence 3.
class _Rig {
  _Rig(
    this.async,
    this.folder, {
    required this.timeToStart,
    int place = 0,
    IAudioOutput? realOutput,
  }) {
    output.timeToStart = timeToStart;
    narrator = BookNarrator(
      output: realOutput ?? output,
      speechMaker: (voices) => maker = FakeSpeechMaker(voices, folder),
      activity: FakeWorkActivity(),
      onError: (error, _) => errors.add(error),
    );
    repository = FakeListeningRepository([
      listeningBook(1, place: place),
      listeningBook(2, title: 'Persuasion', place: 6, voice: 5),
    ]);
    bloc = ListeningBloc(
      repository: repository,
      narrator: narrator,
      controls: controls,
      sound: sound,
      speed: 1,
    );
    add(const ListeningEvent.voicesChanged('/voices'));
  }

  final FakeAsync async;
  final Directory folder;

  /// The files of the sentences, in the order they were made.
  List<String> get files {
    int number(String path) => int.parse(path.split('/').last.split('.').first);
    return [for (final file in folder.listSync()) file.path]
      ..sort((a, b) => number(a).compareTo(number(b)));
  }

  /// What the player needs before a sentence sounds in the silence.
  final Duration timeToStart;
  final FakeAudioOutput output = FakeAudioOutput();
  final FakeMediaControls controls = FakeMediaControls();
  final FakeSoundSession sound = FakeSoundSession();

  /// What the narrator told of what went wrong.
  final List<Object> errors = <Object>[];
  late FakeSpeechMaker maker;
  late final BookNarrator narrator;
  late final FakeListeningRepository repository;
  late final ListeningBloc bloc;

  ListeningData get data => bloc.state.data;
  (int, NarrationStatus) get at => (data.sentence, data.status);

  void add(ListeningEvent event) {
    bloc.add(event);
    async.flushMicrotasks();
  }

  void interrupt(SoundInterruption interruption) {
    sound.interrupt(interruption);
    async.flushMicrotasks();
  }

  /// Every sentence the narrator wants is made.
  void make() {
    while (maker.busy > 0) {
      maker.finish();
      async.flushMicrotasks();
    }
  }

  void fail() {
    maker.fail();
    async.flushMicrotasks();
  }

  /// What is to sound does so: the quiet after a jump is over, and the player has started.
  void sounds() {
    make();
    async.elapse(quietAfterJump + timeToStart);
    make();
    async.elapse(timeToStart);
  }

  /// The sentence that sounds ends.
  void ends() {
    output.end();
    async.flushMicrotasks();
    make();
  }

  void playBook() {
    add(const ListeningEvent.open(1, play: true));
    sounds();
  }

  void close() {
    // Not one after the other: the end of the bloc comes on the real time.
    unawaited(bloc.close());
    async.flushMicrotasks();
    unawaited(narrator.close());
    async.flushMicrotasks();
  }
}

void main() {
  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
  });

  /// In fake time, with a player that needs 100, 350 and 500 ms to start: less and more than the
  /// quiet after a jump.
  void listening(String name, void Function(_Rig rig) body, {int place = 0}) {
    for (final milliseconds in [100, 350, 500]) {
      test('$name, with a start of $milliseconds ms', () {
        final folder = Directory.systemTemp.createTempSync('listening_narrator_test');
        addTearDown(() => folder.deleteSync(recursive: true));
        fakeAsync((async) {
          final rig = _Rig(
            async,
            folder,
            timeToStart: Duration(milliseconds: milliseconds),
            place: place,
          );
          body(rig);
          rig.close();
          expect(async.pendingTimers, isEmpty);
          expect(folder.listSync(), isEmpty);
        });
      });
    }
  }

  /// Sentence 3, the last of the chapter, is read once and to its end; then all is quiet, and Play
  /// goes on with the next chapter.
  void expectLastSentenceRead(_Rig rig) {
    rig.output.heard.clear();
    expect(rig.data.isPlaying, isTrue);
    rig.sounds();
    expect(rig.output.heard, [3]);
    expect(rig.at, (3, NarrationStatus.playing));
    expect(rig.data.sleepTimer, isNotNull);

    rig.ends();
    expect(rig.at, (4, NarrationStatus.paused));
    expect(rig.output.isPlaying, isFalse);
    expect(rig.data.sleepTimer, isNull);
    expect(rig.repository.saved.last, '1: 4');
    expect(rig.controls.shown?.playing, isFalse);
    rig.async.elapse(_minute);
    expect(rig.output.heard, [3]);

    rig
      ..add(const ListeningEvent.play())
      ..sounds();
    expect(rig.output.heard, [3, 4]);
    expect(rig.at, (4, NarrationStatus.playing));
    rig.ends();
    expect(rig.at, (5, NarrationStatus.playing));
  }

  group('the sleep timer', () {
    listening('set while paused on the last sentence: Play reads it', place: 3, (rig) {
      rig
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.play());
      expectLastSentenceRead(rig);
    });

    listening('the same with that sentence ready', place: 2, (rig) {
      rig
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.nextSentence())
        ..sounds()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.play());
      expect(rig.at, (3, NarrationStatus.playing)); // shown before it sounds
      expect(rig.output.heard, isEmpty);
      expectLastSentenceRead(rig);
    });

    listening('a pause, Next to the last sentence, Play: it is read', place: 2, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.pause())
        ..add(const ListeningEvent.nextSentence())
        ..add(const ListeningEvent.play());
      expectLastSentenceRead(rig);
    });

    listening('a call while the last sentence is prepared after a jump: read after it', place: 2, (
      rig,
    ) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.nextSentence())
        ..interrupt(SoundInterruption.began)
        ..sounds();
      expect(rig.at, (3, NarrationStatus.paused));
      expect(rig.output.heard, [2]);
      rig.interrupt(SoundInterruption.over);
      expectLastSentenceRead(rig);
    });

    listening('the minutes are up, and another book is opened with Play: it is read on', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_quarter));
      rig.async.elapse(const Duration(minutes: 16));
      rig.output.heard.clear();
      rig
        ..add(const ListeningEvent.open(2, play: true))
        ..sounds();
      expect(rig.at, (6, NarrationStatus.playing));
      rig
        ..ends()
        ..ends();
      expect(rig.at, (8, NarrationStatus.playing));
      expect(rig.output.heard, [6, 7, 8]);
    });

    listening('set just after a jump to the last sentence: it is read', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.jumpTo(3))
        ..add(const ListeningEvent.sleepTimerSet(_chapter));
      expectLastSentenceRead(rig);
    });

    listening('a jump to the last sentence while playing: it is read', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.jumpTo(3));
      expectLastSentenceRead(rig);
    });

    listening('the chapter comes to its end by itself: the last sentence is read', place: 2, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..ends();
      expect(rig.output.heard, [2, 3]);
      rig.ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.output.heard, [2, 3]);
      expect(rig.data.sleepTimer, isNull);
    });

    listening('off during its last sentence: the book goes on, nothing is heard twice', place: 3, (
      rig,
    ) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.sleepTimerSet(null))
        ..make();
      expect(rig.at, (3, NarrationStatus.playing));
      rig
        ..ends()
        ..ends();
      expect(rig.at, (5, NarrationStatus.playing));
      expect(rig.output.heard, [3, 4, 5]);
    });

    listening('off before its last sentence sounds: the same', place: 3, (rig) {
      rig
        ..add(const ListeningEvent.open(1, play: true))
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..make()
        ..add(const ListeningEvent.sleepTimerSet(null))
        ..sounds()
        ..ends()
        ..ends();
      expect(rig.at, (5, NarrationStatus.playing));
      expect(rig.output.heard, [3, 4, 5]);
    });

    listening('the last sentence cannot be made: it counts as read', place: 3, (rig) {
      rig
        ..add(const ListeningEvent.open(1, play: true))
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..fail()
        ..sounds();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.output.heard, isEmpty);
      expect(rig.data.sleepTimer, isNull);
      expect(rig.repository.saved.last, '1: 4');
    });

    listening('the last sentence was skipped behind the one before: silent in the next chapter', (
      rig,
    ) {
      rig.output.refused.add(3);
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.jumpTo(2))
        ..sounds()
        ..ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.output.isPlaying, isFalse);
      expect(rig.data.sleepTimer, isNull);
      rig.async.elapse(_minute);
      expect(rig.at, (4, NarrationStatus.paused));
      // The player tells of the skipped one only when the next begins: that one is cut off.
      expect(rig.output.heard, [0, 2, 4]);
    });

    listening('the minutes do not run during a call, and are up after it', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_quarter));
      rig.async.elapse(const Duration(minutes: 14, seconds: 50));
      rig.interrupt(SoundInterruption.began);
      rig.async.elapse(const Duration(hours: 1));
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.playing));
      expect(rig.data.sleepTimer, _quarter);

      rig
        ..async.elapse(const Duration(seconds: 11))
        ..ends();
      expect(rig.at, (1, NarrationStatus.paused));
      expect(rig.output.heard, [0]);
      expect(rig.data.sleepTimer, isNull);
    });

    listening('a call after the minutes are up: the sentence is read to its end after it', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_quarter));
      rig.async.elapse(const Duration(minutes: 16));
      rig
        ..interrupt(SoundInterruption.began)
        ..sounds();
      expect(rig.at, (0, NarrationStatus.paused));
      rig
        ..interrupt(SoundInterruption.over)
        ..sounds();
      expect(rig.at, (0, NarrationStatus.playing));
      rig.ends();
      expect(rig.at, (1, NarrationStatus.paused));
      expect(rig.output.heard, [0]);
      expect(rig.data.sleepTimer, isNull);
    });

    listening('a jump after the minutes are up: that sentence is read, then quiet', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_quarter));
      rig.async.elapse(const Duration(minutes: 16));
      rig
        ..add(const ListeningEvent.jumpTo(7))
        ..sounds();
      expect(rig.at, (7, NarrationStatus.playing));
      rig.ends();
      expect(rig.at, (8, NarrationStatus.paused));
      expect(rig.output.heard, [0, 7]);
      expect(rig.data.sleepTimer, isNull);
    });

    listening('another voice during the last sentence: it is read in that one, then quiet', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(_chapter))
        ..add(const ListeningEvent.jumpTo(3))
        ..sounds()
        ..add(const ListeningEvent.voiceChanged(8));
      expect(rig.maker.asked.last, (text: 'Sentence 3.', voice: 8, language: 'en'));
      expectLastSentenceRead(rig);
    });
  });

  group('places', () {
    listening('ten quick Next with everything ready: only the last is heard, and saved', (rig) {
      rig.add(const ListeningEvent.open(1));
      for (var sentence = 1; sentence <= 10; sentence++) {
        rig
          ..add(ListeningEvent.jumpTo(sentence))
          ..make();
      }
      rig
        ..add(const ListeningEvent.jumpTo(0))
        ..make()
        ..add(const ListeningEvent.play())
        ..sounds();
      expect(rig.output.heard, [0]);
      final asked = rig.maker.asked.length;

      for (var i = 0; i < 10; i++) {
        rig.add(const ListeningEvent.nextSentence());
        rig.async.elapse(const Duration(milliseconds: 50));
      }
      rig.sounds();
      expect(rig.at, (10, NarrationStatus.playing));
      expect(rig.output.heard, [0, 10]);
      expect(rig.repository.saved.last, '1: 10');
      expect(rig.maker.texts.skip(asked), isNot(contains('Sentence 10.')));
    });

    listening('the player refuses everything: failed, the place stays, and Play goes on there', (
      rig,
    ) {
      rig.output.refused.addAll([for (var i = 0; i < 12; i++) i]);
      rig
        ..add(const ListeningEvent.open(1, sentence: 4, play: true))
        ..sounds()
        ..sounds()
        ..sounds();
      expect(rig.at, (4, NarrationStatus.failed));
      expect(rig.data.isPlaying, isFalse);
      expect(rig.controls.shown?.playing, isFalse);
      expect(rig.output.heard, isEmpty);
      expect(rig.repository.saved.last, '1: 4');

      rig.output.refused.clear();
      rig
        ..add(const ListeningEvent.play())
        ..sounds();
      expect(rig.at, (4, NarrationStatus.playing));
      expect(rig.output.heard, [4]);
      rig.ends();
      expect(rig.repository.saved.last, '1: 5');
    });

    listening('no sentence can be made: the same', place: 4, (rig) {
      rig
        ..add(const ListeningEvent.open(1, play: true))
        ..fail()
        ..fail()
        ..fail();
      expect(rig.at, (4, NarrationStatus.failed));
      expect(rig.repository.saved.last, '1: 4');
      rig
        ..add(const ListeningEvent.play())
        ..sounds();
      expect(rig.output.heard, [4]);
    });

    listening('the player stands still at three: the place goes back to the first of them', (rig) {
      rig
        ..playBook()
        ..ends()
        ..ends()
        ..ends();
      expect(rig.repository.saved.last, '1: 3');
      rig.output.getStuck(1);
      rig.async.flushMicrotasks();
      expect(rig.at, (1, NarrationStatus.failed));
      expect(rig.repository.saved.last, '1: 1');

      rig.output.heard.clear();
      rig
        ..add(const ListeningEvent.play())
        ..sounds();
      expect(rig.output.heard, [1]);
    });
  });

  // With the real output as well. Android comes to such a file as if it played it: `ready`, only without
  // a length. It gives up at once or after about two seconds.
  group('files that the player on Android cannot play', () {
    void onAndroid(
      String name,
      void Function(_Rig rig, FakeAudioPlayer player, List<(int, NarrationStatus)> shown) body,
    ) {
      test(name, () {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final folder = Directory.systemTemp.createTempSync('listening_narrator_test');
        addTearDown(() => folder.deleteSync(recursive: true));
        fakeAsync((async) {
          final player = FakeAudioPlayer();
          final output = AudioOutput(player: player, onError: (_, _) {});
          final rig = _Rig(async, folder, timeToStart: Duration.zero, realOutput: output);
          final shown = <(int, NarrationStatus)>[];
          rig.bloc.stream.listen((state) => shown.add((state.data.sentence, state.data.status)));
          rig
            ..add(const ListeningEvent.open(1, play: true))
            ..make();
          expect(rig.at, (0, NarrationStatus.playing));
          body(rig, player, shown);
          rig.close();
          unawaited(output.close());
          async.flushMicrotasks();
          expect(async.pendingTimers, isEmpty);
        });
      });
    }

    /// The player comes to the file at [index], and gives up.
    void meetBroken(_Rig rig, FakeAudioPlayer player, int index) {
      player.become(ProcessingState.ready, index, duration: null);
      rig.async.flushMicrotasks();
      player.become(ProcessingState.buffering, index, duration: null);
      rig.async.elapse(const Duration(seconds: 2));
      player.refuse(index);
      rig.async.flushMicrotasks();
      rig.make();
    }

    onAndroid('one: neither marked nor saved, and the one after it is read', (rig, player, shown) {
      meetBroken(rig, player, 1);

      expect(rig.at, (2, NarrationStatus.playing));
      expect(shown.map((state) => state.$1), isNot(contains(1)));
      expect(rig.repository.saved, isNot(contains('1: 1')));
      expect(rig.repository.saved.last, '1: 2');
    });

    onAndroid('three in a row: failed at the first of them', (rig, player, shown) {
      // The next two are refused when they are loaded.
      player.gone.addAll([for (final file in rig.files.skip(2).take(2)) file]);
      meetBroken(rig, player, 1);

      expect(rig.at, (1, NarrationStatus.failed));
      expect(player.playing, isFalse);
      final read = [
        for (final (sentence, status) in shown)
          if (status == NarrationStatus.playing) sentence,
      ];
      expect(read.toSet().difference({0}), isEmpty);
      expect(rig.repository.saved.toSet().difference({'1: 0', '1: 1'}), isEmpty);
    });
  });

  group('a call', () {
    /// Nothing is heard during the call, and 5 once after it.
    void expectHeardAfterCall(_Rig rig) {
      rig.output.heard.clear();
      rig
        ..interrupt(SoundInterruption.began)
        ..sounds();
      rig.async.elapse(_minute);
      expect(rig.at, (5, NarrationStatus.paused));
      expect(rig.output.heard, isEmpty);

      rig
        ..interrupt(SoundInterruption.over)
        ..sounds();
      expect(rig.at, (5, NarrationStatus.playing));
      expect(rig.output.heard, [5]);
      expect(rig.repository.saved.last, '1: 5');
    }

    listening('while a sentence is being prepared: heard after it', place: 5, (rig) {
      rig.add(const ListeningEvent.open(1, play: true));
      expect(rig.at, (5, NarrationStatus.preparing));
      expectHeardAfterCall(rig);
    });

    listening('while the player starts: heard after it', place: 5, (rig) {
      rig
        ..add(const ListeningEvent.open(1, play: true))
        ..make();
      expect(rig.at, (5, NarrationStatus.playing));
      expect(rig.output.heard, isEmpty);
      expectHeardAfterCall(rig);
    });

    listening('in the quiet after a jump: heard after it', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.jumpTo(5))
        ..make();
      rig.async.elapse(const Duration(milliseconds: 200));
      expectHeardAfterCall(rig);
    });

    listening('that begins and ends in the quiet after a jump: heard once', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.jumpTo(5));
      rig.output.heard.clear();
      rig
        ..async.elapse(const Duration(milliseconds: 100))
        ..interrupt(SoundInterruption.began)
        ..async.elapse(const Duration(milliseconds: 100))
        ..interrupt(SoundInterruption.over)
        ..sounds();
      expect(rig.at, (5, NarrationStatus.playing));
      expect(rig.output.heard, [5]);
    });
  });

  group('the fake narrator shows what the real one does', () {
    for (final (name, steps) in <(String, List<_Step>)>[
      ('play, pause and play', [_play, _ready, _sounds, _pause, _play, _ends, _pause, _play]),
      ('play before anything is ready, and a pause', [_play, _pause, _ready, _play, _sounds]),
      ('a jump while playing', [_play, _ready, _sounds, _jump(7), _ready, _sounds, _ends]),
      ('a jump while paused', [_jump(7), _ready, _play, _sounds, _pause, _jump(2), _play]),
      ('a jump past the ends', [_jump(40), _jump(-3)]),
      ('the end of the book', [_jump(11), _play, _ready, _sounds, _ends, _play, _ready, _pause]),
      (
        'a jump and another voice after the end',
        [_jump(11), _play, _ready, _sounds, _ends, _voice(3), _jump(5), _play],
      ),
      ('the pause after the sentence', [_play, _ready, _wish, _sounds, _ends, _play, _sounds]),
      (
        'that pause, ordered before the next one was made',
        [_play, _wish, _ready, _sounds, _endsWithNothingReady, _play, _ready, _sounds],
      ),
      (
        'a sentence that ends before the next one is made',
        [_play, _first, _sounds, _endsWithNothingReady, _ready, _sounds],
      ),
      ('that pause at the end of the book', [_jump(11), _play, _wish, _ready, _sounds, _ends]),
      ('that pause taken back', [_play, _ready, _wish, _play, _sounds, _ends, _ends]),
      ('that pause forgotten by a jump', [_play, _ready, _wish, _jump(4), _ready, _sounds, _ends]),
      ('that pause ordered while paused', [_wish, _play, _ready, _sounds, _ends]),
      (
        'another voice, language and speed',
        [
          _play,
          _ready,
          _sounds,
          _wish,
          _voice(3),
          _ready,
          _sounds,
          _language('ru'),
          _speed(2),
          _ready,
          _sounds,
          _ends,
        ],
      ),
      ('another voice while paused', [_play, _ready, _sounds, _pause, _voice(3), _play, _ready]),
      (
        'the voices removed, and back',
        [
          _play,
          _ready,
          _sounds,
          _wish,
          _voices(null),
          _play,
          _voices('/other'),
          _play,
          _ready,
          _sounds,
          _ends,
        ],
      ),
      (
        'three that fail, and another voice',
        [_play, _fails, _voice(3), _play, _ready, _pause, _play],
      ),
      ('three that fail, and play', [_play, _fails, _play, _ready, _sounds]),
      ('three that fail, and a jump', [_play, _fails, _jump(4), _play]),
      ('another book', [_play, _ready, _sounds, _wish, _open, _play, _ready, _sounds, _ends]),
    ]) {
      test(name, () {
        final folder = Directory.systemTemp.createTempSync('listening_narrator_test');
        addTearDown(() => folder.deleteSync(recursive: true));
        fakeAsync((async) {
          final pair = _Pair(async, folder)..expectSame('at the start');
          for (final (i, step) in [_open, ...steps].indexed) {
            step(pair);
            async.flushMicrotasks();
            pair.expectSame('after step $i');
          }
          unawaited(pair.real.close());
          async.flushMicrotasks();
        });
      });
    }
  });
}

/// Both narrators, each told the same.
class _Pair {
  _Pair(this.async, Directory folder) {
    output.timeToStart = const Duration(milliseconds: 100);
    real = BookNarrator(
      output: output,
      speechMaker: (voices) => maker = FakeSpeechMaker(voices, folder),
      activity: FakeWorkActivity(),
      onError: (_, _) {},
    );
    real.states.listen(realStates.add);
    fake.states.listen(fakeStates.add);
    both((narrator) => narrator.useVoices('/voices'));
    async.flushMicrotasks();
  }

  final FakeAsync async;
  final FakeAudioOutput output = FakeAudioOutput();
  final FakeNarrator fake = FakeNarrator();
  final List<NarrationState> realStates = <NarrationState>[];
  final List<NarrationState> fakeStates = <NarrationState>[];
  late FakeSpeechMaker maker;
  late final BookNarrator real;

  void both(void Function(IBookNarrator narrator) command) => [real, fake].forEach(command);

  void make() {
    while (maker.busy > 0) {
      maker.finish();
      async.flushMicrotasks();
    }
  }

  void expectSame(String when) {
    expect(fake.state, real.state, reason: when);
    expect(fakeStates, realStates, reason: when);
    expect(fake.heard, output.heard, reason: when);
  }
}

typedef _Step = void Function(_Pair pair);

void _open(_Pair pair) => pair.both(
  (narrator) => narrator.open(
    sentences: [for (var i = 0; i < 12; i++) 'Sentence $i.'],
    at: 0,
    voice: 0,
    language: 'en',
    speed: 1,
  ),
);
void _play(_Pair pair) => pair.both((narrator) => narrator.play());
void _pause(_Pair pair) => pair.both((narrator) => narrator.pause());
void _wish(_Pair pair) => pair.both((narrator) => narrator.pauseAfterSentence());
_Step _jump(int sentence) =>
    (pair) => pair.both((narrator) => narrator.jumpTo(sentence));
_Step _voice(int voice) =>
    (pair) => pair.both((narrator) => narrator.setVoice(voice));
_Step _language(String language) =>
    (pair) => pair.both((narrator) => narrator.setLanguage(language));
_Step _speed(double speed) =>
    (pair) => pair.both((narrator) => narrator.setSpeed(speed));
_Step _voices(String? directory) =>
    (pair) => pair.both((narrator) => narrator.useVoices(directory));

/// The sentences are made, and the quiet after a jump is over; the player has not started.
void _ready(_Pair pair) {
  pair.output.timeToStart = quietAfterJump * 2;
  pair
    ..make()
    ..async.elapse(quietAfterJump)
    ..make();
  pair.fake.ready();
}

void _sounds(_Pair pair) {
  pair.async.elapse(quietAfterJump * 2);
  pair.fake.sound();
}

/// Only the sentence it stands at is made.
void _first(_Pair pair) {
  pair.output.timeToStart = quietAfterJump * 2;
  pair.maker.finish();
  pair.async.flushMicrotasks();
  pair.fake.ready();
}

void _ends(_Pair pair) {
  pair.output.end();
  pair.async.flushMicrotasks();
  pair.make();
  pair.fake.end();
}

void _endsWithNothingReady(_Pair pair) {
  pair.output.end();
  pair.async.flushMicrotasks();
  pair.fake.end(nextIsReady: false);
}

/// Three in a row cannot be made.
void _fails(_Pair pair) {
  final maker = pair.maker;
  for (var i = 0; i < 3; i++) {
    maker.fail();
    pair.async.flushMicrotasks();
  }
  pair.realStates.removeWhere(
    (state) => state.status == NarrationStatus.preparing && state.sentence > 0,
  );
  pair.fake.show(0, NarrationStatus.failed);
}
