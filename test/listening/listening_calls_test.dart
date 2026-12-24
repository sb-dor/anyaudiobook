import 'dart:async';

import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:audio_session/audio_session.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_audio_session.dart';
import '../helpers/fake_listening.dart';

/// Calls that come while the bloc and the real [SoundSession] wait for the device.
void main() {
  late FakeAudioSession device;
  late FakeNarrator narrator;
  late FakeMediaControls controls;
  late FakeListeningRepository repository;
  late ListeningBloc bloc;
  late List<Object> errors;
  late bool inCall;

  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
  });

  Future<void> start(TargetPlatform platform) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    device = FakeAudioSession();
    narrator = FakeNarrator();
    controls = FakeMediaControls();
    repository = FakeListeningRepository([listeningBook(1), listeningBook(2)]);
    errors = <Object>[];
    inCall = false;
    bloc = fakeListeningBloc(
      repository: repository,
      narrator: narrator,
      controls: controls,
      sound: SoundSession(
        open: () async => device,
        isInCall: () async => inCall,
        onError: (error, _) => errors.add(error),
      ),
    );
    addTearDown(bloc.close);
    bloc
      ..add(const ListeningEvent.voicesChanged('/voices'))
      ..add(const ListeningEvent.open(1));
    await pumpEventQueue();
  }

  /// Presses Play, and leaves the request for the sound without an answer.
  Future<Completer<void>> pressPlay() async {
    final asking = device.asking = Completer<void>();
    bloc.add(const ListeningEvent.play());
    await pumpEventQueue();
    expect(device.calls.last, 'true');
    expect(narrator.calls, isNot(contains('play')));
    return asking;
  }

  Future<void> answer(Completer<void> asking) async {
    device.asking = null;
    asking.complete();
    await pumpEventQueue();
  }

  /// A call begins, or ends, in the words of the platform.
  Future<void> call({required bool begins}) async {
    inCall = begins;
    final type = begins && defaultTargetPlatform == TargetPlatform.iOS
        ? AudioInterruptionType.unknown
        : AudioInterruptionType.pause;
    device.interruptions.add(AudioInterruptionEvent(begins, type));
    await pumpEventQueue();
  }

  /// Silent, and it goes on after the call.
  void expectWaiting() {
    expect(narrator.state.status, NarrationStatus.paused);
    expect(bloc.state.data.goesOnAfterCall, isTrue);
    expect(controls.shown?.playing, isTrue);
  }

  void expectPlaying() {
    expect(narrator.state.status, NarrationStatus.preparing);
    expect(bloc.state.data.status, NarrationStatus.preparing);
    expect(bloc.state.data.goesOnAfterCall, isFalse);
  }

  for (final platform in <TargetPlatform>[TargetPlatform.android, TargetPlatform.iOS]) {
    group('on ${platform.name}', () {
      test('a call that begins while Play waits is waited out, though the answer is yes', () async {
        await start(platform);
        final asking = await pressPlay();
        await call(begins: true);
        await answer(asking);
        expectWaiting();
        expect(narrator.calls, isNot(contains('play')));
        await call(begins: false);
        expectPlaying();
        expect(errors, isEmpty);
      });

      test('the same when a paused book is played again', () async {
        await start(platform);
        bloc
          ..add(const ListeningEvent.play())
          ..add(const ListeningEvent.pause());
        await pumpEventQueue();
        narrator.calls.clear();
        final asking = await pressPlay();
        await call(begins: true);
        await answer(asking);
        expectWaiting();
        await call(begins: false);
        expectPlaying();
      });

      test('a call that begins and ends while Play waits does not keep it silent', () async {
        await start(platform);
        final asking = await pressPlay();
        await call(begins: true);
        await call(begins: false);
        await answer(asking);
        expectPlaying();
        expect(narrator.count('play'), 1);
      });

      test('a second call right after the first is waited out too', () async {
        await start(platform);
        final asking = await pressPlay();
        await call(begins: true);
        await call(begins: false);
        await call(begins: true);
        if (platform == TargetPlatform.iOS) device.failure = PlatformException(code: '561017449');
        await answer(asking);
        expectWaiting();
        expect(narrator.calls, isNot(contains('play')));
        device.failure = null;
        await call(begins: false);
        expectPlaying();
        expect(errors, isEmpty);
      });

      test('a second call that begins as the book goes on after the first is waited out', () async {
        await start(platform);
        bloc.add(const ListeningEvent.play());
        await pumpEventQueue();
        await call(begins: true);
        expectWaiting();
        final asking = device.asking = Completer<void>();
        await call(begins: false);
        await call(begins: true);
        await answer(asking);
        expectWaiting();
        await call(begins: false);
        expectPlaying();
      });

      test('Pause during the call that came while Play waited is for good', () async {
        await start(platform);
        final asking = await pressPlay();
        await call(begins: true);
        await answer(asking);
        bloc.add(const ListeningEvent.pause());
        await call(begins: false);
        expect(narrator.state.status, NarrationStatus.paused);
        expect(controls.shown?.playing, isFalse);
      });

      test('a call told late, before the sound was had again, does not pause', () async {
        await start(platform);
        repository.opening = Completer<void>();
        bloc.add(const ListeningEvent.open(2, play: true));
        await pumpEventQueue();
        // Another app, which gives the sound back when asked.
        await call(begins: true);
        inCall = false;
        repository.opening!.complete();
        await pumpEventQueue();
        expectPlaying();
      });
    });
  }

  test('on iOS a request refused by the call that began meanwhile is made after it', () async {
    for (final endsMeanwhile in <bool>[false, true]) {
      await start(TargetPlatform.iOS);
      final asking = await pressPlay();
      await call(begins: true);
      if (endsMeanwhile) await call(begins: false);
      device.failure = PlatformException(code: '561017449');
      if (endsMeanwhile) {
        // The request after the end of the call succeeds.
        asking.complete();
        device.asking = Completer<void>();
        await pumpEventQueue();
        device.failure = null;
        device.asking!.complete();
        await pumpEventQueue();
      } else {
        await answer(asking);
        expectWaiting();
        device.failure = null;
        await call(begins: false);
      }
      expectPlaying();
      expect(errors, isEmpty);
    }
  });

  test('on Android a request refused by a call leaves the book paused: no end is told', () async {
    await start(TargetPlatform.android);
    final asking = await pressPlay();
    device.granted = false;
    await call(begins: true);
    await answer(asking);
    expect(narrator.state.status, NarrationStatus.paused);
    expect(bloc.state.data.goesOnAfterCall, isFalse);
    expect(controls.shown, isNull);
  });
}
