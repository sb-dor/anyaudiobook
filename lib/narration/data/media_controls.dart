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
