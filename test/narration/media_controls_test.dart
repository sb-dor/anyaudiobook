import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:audio_service/audio_service.dart' hide MediaButton;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MediaControls controls;
  late List<BaseAudioHandler> handlers;
  late List<AudioServiceConfig> configs;
  late List<MediaButton> pressed;

  setUp(() {
    handlers = <BaseAudioHandler>[];
    configs = <AudioServiceConfig>[];
    pressed = <MediaButton>[];
    controls = MediaControls(
      labels: () => const MediaLabels(
        channel: 'Listening',
        play: 'Play',
        pause: 'Pause',
        next: 'Next sentence',
        previous: 'Previous sentence',
      ),
      connect: (handler, config) async {
        handlers.add(handler);
        configs.add(config);
      },
    );
    controls.buttons.listen(pressed.add);
  });

  Future<BaseAudioHandler> show({
    String title = 'Emma',
    String chapter = 'One',
    bool playing = true,
  }) async {
    await controls.show(title: title, chapter: chapter, playing: playing);
    return handlers.single;
  }

  test('starts the service with the first book, once', () async {
    expect(handlers, isEmpty);
    await show();
    await show(chapter: 'Two');
    expect(handlers, hasLength(1));
    expect(configs.single.androidNotificationChannelName, 'Listening');
  });

  test('shows the book, the chapter and three buttons', () async {
    final handler = await show();
    expect(handler.mediaItem.value?.title, 'Emma');
    expect(handler.mediaItem.value?.artist, 'One');
    var state = handler.playbackState.value;
    expect((state.playing, state.processingState), (true, AudioProcessingState.ready));
    expect(
      [for (final control in state.controls) control.label],
      ['Previous sentence', 'Pause', 'Next sentence'],
    );
    expect(state.androidCompactActionIndices, [0, 1, 2]);

    await show(playing: false);
    state = handler.playbackState.value;
    expect(state.playing, isFalse);
    expect(state.controls[1].label, 'Play');
  });

  test('tells of every button, and of the one button of headphones', () async {
    final handler = await show();
    await handler.play();
    await handler.pause();
    await handler.skipToNext();
    await handler.skipToPrevious();
    await handler.click();
    await show(playing: false);
    await handler.click();
    await pumpEventQueue();
    expect(pressed, const [
      MediaButton.play,
      MediaButton.pause,
      MediaButton.next,
      MediaButton.previous,
      MediaButton.pause,
      MediaButton.play,
    ]);
  });

  test('a stop from outside pauses', () async {
    final handler = await show();
    await handler.stop();
    await pumpEventQueue();
    expect(pressed, [MediaButton.pause]);
  });

  test('hides, and is back with the next play', () async {
    final handler = await show();
    await controls.hide();
    var state = handler.playbackState.value;
    expect((state.playing, state.processingState), (false, AudioProcessingState.idle));
    await show();
    state = handler.playbackState.value;
    expect((state.playing, state.processingState), (true, AudioProcessingState.ready));
  });

  test('a notification swiped away stays away while paused', () async {
    final handler = await show();
    await show(playing: false);
    await handler.onNotificationDeleted();
    expect(handler.playbackState.value.processingState, AudioProcessingState.idle);
    await show(chapter: 'Two', playing: false);
    expect(handler.playbackState.value.processingState, AudioProcessingState.idle);
    await show(chapter: 'Two');
    expect(handler.playbackState.value.processingState, AudioProcessingState.ready);
    expect(handler.mediaItem.value?.artist, 'Two');
  });

  test(
    'the app taken from the recent ones: a book that plays goes on, a paused one ends',
    () async {
      final handler = await show();
      await handler.onTaskRemoved();
      expect(handler.playbackState.value.processingState, AudioProcessingState.ready);
      await show(playing: false);
      await handler.onTaskRemoved();
      expect(handler.playbackState.value.processingState, AudioProcessingState.idle);
    },
  );

  test('hiding what was never shown starts nothing', () async {
    await controls.hide();
    expect(handlers, isEmpty);
  });

  test('a service that does not start fails every show, and is started once', () async {
    var starts = 0;
    controls = MediaControls(
      labels: () => const MediaLabels(channel: '', play: '', pause: '', next: '', previous: ''),
      connect: (_, _) async {
        starts++;
        throw StateError('no service');
      },
    );
    await expectLater(show, throwsStateError);
    await expectLater(show, throwsStateError);
    expect(starts, 1);
  });
}
