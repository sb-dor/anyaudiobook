import 'dart:async';

import 'package:audio_service/audio_service.dart' hide MediaButton;
import 'package:meta/meta.dart';

/// The controls outside the app: the lock screen, the notification, headphones and media keys.
abstract interface class IMediaControls {
  /// The buttons pressed there.
  Stream<MediaButton> get buttons;

  /// Shows the book and the chapter with the buttons, or changes what is shown.
  Future<void> show({required String title, required String chapter, required bool playing});

  /// Takes them away.
  Future<void> hide();
}

enum MediaButton { play, pause, next, previous }

/// What the system shows or reads out for the buttons, and calls the notifications of the player.
@immutable
final class MediaLabels {
  const MediaLabels({
    required this.channel,
    required this.play,
    required this.pause,
    required this.next,
    required this.previous,
  });

  final String channel;
  final String play;
  final String pause;
  final String next;
  final String previous;
}

/// Starts the service of the system with a handler of its buttons.
typedef ConnectMedia = Future<void> Function(BaseAudioHandler handler, AudioServiceConfig config);

/// [IMediaControls] with `audio_service`. On Android it is also what keeps the app at work with the
/// screen off: a foreground service, for as long as the controls show a playing book.
final class MediaControls implements IMediaControls {
  /// [labels] is asked once, at the first [show].
  MediaControls({required this._labels, @visibleForTesting this._connect = _start});

  final MediaLabels Function() _labels;
  final ConnectMedia _connect;

  // As long as the app.
  // ignore: close_sinks
  final StreamController<MediaButton> _buttons = StreamController<MediaButton>.broadcast();

  /// The service starts with the first book, and only once: the package allows no second time.
  late final Future<_Handler> _handler = () async {
    final labels = _labels();
    final handler = _Handler(labels, _buttons.add);
    await _connect(
      handler,
      AudioServiceConfig(
        androidNotificationChannelId: 'com.bdaynabday.anyaudiobook.listening',
        androidNotificationChannelName: labels.channel,
        androidNotificationIcon: 'drawable/ic_notification',
        // Or a button of headphones would start the app, where no book is open.
        androidResumeOnClick: false,
      ),
    );
    return handler;
  }();
  bool _isStarted = false;

  static Future<void> _start(BaseAudioHandler handler, AudioServiceConfig config) =>
      AudioService.init(builder: () => handler, config: config);

  @override
  Stream<MediaButton> get buttons => _buttons.stream;

  @override
  Future<void> show({required String title, required String chapter, required bool playing}) async {
    _isStarted = true;
    (await _handler).show(title: title, chapter: chapter, playing: playing);
  }

  @override
  Future<void> hide() async {
    if (_isStarted) (await _handler).hide();
  }
}

/// What the system asks of the app, and what it shows.
final class _Handler extends BaseAudioHandler {
  _Handler(this._labels, this._press);

  final MediaLabels _labels;
  final void Function(MediaButton button) _press;

  bool get _isShown => playbackState.value.processingState != AudioProcessingState.idle;

  void show({required String title, required String chapter, required bool playing}) {
    // Only playing brings the controls on, also after they were swiped away.
    if (!playing && !_isShown) return;
    mediaItem.add(MediaItem(id: 'book', title: title, artist: chapter));
    playbackState.add(
      PlaybackState(
        processingState: AudioProcessingState.ready,
        playing: playing,
        controls: <MediaControl>[
          _control(MediaControl.skipToPrevious, _labels.previous),
          if (playing)
            _control(MediaControl.pause, _labels.pause)
          else
            _control(MediaControl.play, _labels.play),
          _control(MediaControl.skipToNext, _labels.next),
        ],
        androidCompactActionIndices: const <int>[0, 1, 2],
        systemActions: const <MediaAction>{
          MediaAction.play,
          MediaAction.pause,
          MediaAction.playPause,
        },
      ),
    );
  }

  void hide() => playbackState.add(PlaybackState());

  MediaControl _control(MediaControl control, String label) =>
      MediaControl(androidIcon: control.androidIcon, label: label, action: control.action);

  @override
  Future<void> play() async => _press(MediaButton.play);

  @override
  Future<void> pause() async => _press(MediaButton.pause);

  /// The app decides when the controls go.
  @override
  Future<void> stop() async => _press(MediaButton.pause);

  @override
  Future<void> skipToNext() async => _press(MediaButton.next);

  @override
  Future<void> skipToPrevious() async => _press(MediaButton.previous);

  /// Swiped away, which Android allows while paused.
  @override
  Future<void> onNotificationDeleted() async => hide();

  /// The app was taken from the recent ones. A book that plays goes on, with these controls.
  @override
  Future<void> onTaskRemoved() async {
    if (!playbackState.value.playing) hide();
  }
}
