import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_listening.dart';

/// The voice waits while the listener writes, and goes on after it unless the listener wished
/// otherwise in between.
void main() {
  late FakeNarrator narrator;
  late FakeMediaControls controls;
  late FakeSoundSession sound;
  late ListeningBloc bloc;

  Future<void> send(ListeningEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  bool plays() => bloc.state.data.isPlaying;

  setUp(() async {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    narrator = FakeNarrator();
    controls = FakeMediaControls();
    sound = FakeSoundSession();
    bloc = fakeListeningBloc(narrator: narrator, controls: controls, sound: sound);
    await send(const ListeningEvent.voicesChanged('/voices'));
    await send(const ListeningEvent.open(1));
  });

  tearDown(() => bloc.close());

  Future<void> play() async {
    await send(const ListeningEvent.play());
    narrator.sound();
    await pumpEventQueue();
    expect(plays(), isTrue);
  }

  test('a voice that reads waits, and goes on where it was', () async {
    await play();
    narrator.end();
    await pumpEventQueue();
    await send(const ListeningEvent.waitForWriting());
    expect(plays(), isFalse);
    expect(controls.shown?.playing, isFalse);
    expect(sound.users, isEmpty);
    await send(const ListeningEvent.written());
    expect(plays(), isTrue);
    expect(narrator.state.sentence, 1);
    expect(bloc.state.data.goesOnAfterWriting, isFalse);
  });

  test('a paused voice stays paused', () async {
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);

    await play();
    await send(const ListeningEvent.pause());
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);
  });

  test('so does one that finished the book just before', () async {
    await send(const ListeningEvent.jumpTo(11));
    await play();
    // The narrator is further than what the bloc has heard of it.
    narrator.end();
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(narrator.state.status, NarrationStatus.finished);
  });

  test('without a book and without voices nothing happens', () async {
    await send(const ListeningEvent.close());
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);
  });

  group('the last wish while writing wins:', () {
    test('paused outside the app', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      controls.press(MediaButton.pause);
      await pumpEventQueue();
      await send(const ListeningEvent.written());
      expect(plays(), isFalse);
    });

    test('played and paused again', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      controls.press(MediaButton.play);
      await pumpEventQueue();
      expect(plays(), isTrue);
      controls.press(MediaButton.pause);
      await pumpEventQueue();
      await send(const ListeningEvent.written());
      expect(plays(), isFalse);
    });

    test('played goes on, and is not begun again', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      controls.press(MediaButton.play);
      await pumpEventQueue();
      final count = narrator.count('play');
      await send(const ListeningEvent.written());
      expect(plays(), isTrue);
      expect(narrator.count('play'), count);
    });

    test('another sentence is where it goes on', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      controls.press(MediaButton.next);
      await pumpEventQueue();
      expect(plays(), isFalse);
      await send(const ListeningEvent.written());
      expect(plays(), isTrue);
      expect(narrator.state.sentence, 1);
    });

    test('headphones taken off keep it silent', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      sound.interrupt(SoundInterruption.lost);
      await pumpEventQueue();
      await send(const ListeningEvent.written());
      expect(plays(), isFalse);
    });

    test('voices that were removed and came back do not start it', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      await send(const ListeningEvent.voicesChanged(null));
      await send(const ListeningEvent.voicesChanged('/voices'));
      await send(const ListeningEvent.written());
      expect(plays(), isFalse);
    });

    test('nor does another book', () async {
      await play();
      await send(const ListeningEvent.waitForWriting());
      await send(const ListeningEvent.open(2));
      await send(const ListeningEvent.written());
      expect(plays(), isFalse);
    });
  });

  test('a call that comes while writing is waited for', () async {
    await play();
    await send(const ListeningEvent.waitForWriting());
    sound.interrupt(SoundInterruption.began);
    await pumpEventQueue();
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);
    expect(bloc.state.data.goesOnAfterCall, isTrue);
    sound.interrupt(SoundInterruption.over);
    await pumpEventQueue();
    expect(plays(), isTrue);
  });

  test('a call that ends while writing does not start the voice before it is written', () async {
    await play();
    sound.interrupt(SoundInterruption.began);
    await pumpEventQueue();
    await send(const ListeningEvent.waitForWriting());
    sound.interrupt(SoundInterruption.over);
    await pumpEventQueue();
    expect(plays(), isFalse);
    await send(const ListeningEvent.written());
    expect(plays(), isTrue);
  });

  test('two sheets that overlap: the voice waits until the last one is closed', () async {
    await play();
    await send(const ListeningEvent.waitForWriting());
    // Another sheet opens while the first one is still leaving.
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);
    expect(bloc.state.data.goesOnAfterWriting, isTrue);
    await send(const ListeningEvent.written());
    expect(plays(), isTrue);
  });

  test('a sheet that opens after the voice was asked to go on has it wait again', () async {
    await play();
    await send(const ListeningEvent.waitForWriting());
    controls.press(MediaButton.play);
    await pumpEventQueue();
    await send(const ListeningEvent.waitForWriting());
    expect(plays(), isFalse);
    await send(const ListeningEvent.written());
    expect(plays(), isFalse);
    await send(const ListeningEvent.written());
    expect(plays(), isTrue);
  });

  test('the sleep timer stays set', () async {
    await send(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()));
    await play();
    await send(const ListeningEvent.waitForWriting());
    await send(const ListeningEvent.written());
    expect(bloc.state.data.sleepTimer, isNotNull);
    expect(plays(), isTrue);
  });
}
