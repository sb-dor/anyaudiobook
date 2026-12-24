import 'package:anyaudiobook/voices/bloc/voice_sample_bloc.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_sample_player.dart';

/// Keeps what the blocs report.
class _Observer extends BlocObserver {
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    errors.add(error);
  }
}

void main() {
  late FakeSamplePlayer player;
  late VoiceSampleBloc bloc;
  late _Observer observer;

  setUp(() {
    final (transformer, previous) = (Bloc.transformer, Bloc.observer);
    Bloc.transformer = sequential<Object?>();
    Bloc.observer = observer = _Observer();
    addTearDown(() {
      Bloc.transformer = transformer;
      Bloc.observer = previous;
    });
    player = FakeSamplePlayer();
    bloc = VoiceSampleBloc(player: player, russian: false);
    addTearDown(bloc.close);
  });

  Future<void> add(VoiceSampleEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  int? playing() => bloc.state.data.playing;

  test('a sample is marked as playing until its end', () async {
    await add(const VoiceSampleEvent.play(3));
    expect(bloc.state, isA<VoiceSample$ProcessingState>());
    expect(playing(), 3);
    expect(player.calls, ['3_en']);

    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[isA<VoiceSample$SuccessfulState>(), isA<VoiceSample$IdleState>()]),
    );
    player.end();
    await states;
    expect(playing(), isNull);
  });

  test('the end of a replaced sample does not end the new one', () async {
    await add(const VoiceSampleEvent.play(3));
    await add(const VoiceSampleEvent.play(4));
    expect(playing(), 4);
    expect(player.calls, ['3_en', '4_en']);
  });

  test('stop stops it, and does nothing in silence', () async {
    await add(const VoiceSampleEvent.stop());
    expect(player.calls, isEmpty);

    await add(const VoiceSampleEvent.play(3));
    await add(const VoiceSampleEvent.stop());
    expect(playing(), isNull);
    expect(player.playing, isFalse);
    expect(bloc.state, isA<VoiceSample$IdleState>());
  });

  test('another language is for the next sample, and at once for the one that plays', () async {
    await add(const VoiceSampleEvent.languageChanged(russian: true));
    expect(player.calls, isEmpty);
    expect(bloc.state.data.russian, isTrue);

    await add(const VoiceSampleEvent.play(3));
    await add(const VoiceSampleEvent.languageChanged(russian: false));
    expect(player.calls, ['3_ru', '3_en']);
    expect(playing(), 3);
  });

  test('a sample that fails is told and no longer marked', () async {
    player.failure = Exception('broken');
    final states = expectLater(
      bloc.stream,
      emitsInOrder(<Matcher>[
        isA<VoiceSample$ProcessingState>(),
        isA<VoiceSample$ErrorState>().having((state) => state.data.playing, 'playing', isNull),
        isA<VoiceSample$IdleState>(),
      ]),
    );
    bloc.add(const VoiceSampleEvent.play(3));
    await states;
    expect(observer.errors, [player.failure]);

    player.failure = null;
    await add(const VoiceSampleEvent.play(3));
    expect(playing(), 3);
  });

  test('closing stops the sample, and leaves the player alone in silence', () async {
    final silent = VoiceSampleBloc(player: player, russian: false);
    await silent.close();
    expect(player.calls, isEmpty);

    await add(const VoiceSampleEvent.play(3));
    await bloc.close();
    await pumpEventQueue();
    expect(player.playing, isFalse);
  });
}
