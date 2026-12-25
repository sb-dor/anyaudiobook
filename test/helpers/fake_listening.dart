import 'dart:async';

import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/data/listening_repository.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';

/// A book of [chapters] chapters with four sentences each, two to a paragraph.
ListeningBook listeningBook(
  int id, {
  String title = 'Emma',
  int chapters = 3,
  int place = 0,
  int voice = 0,
  bool usesDefaultVoice = false,
}) => ListeningBook(
  id: id,
  title: title,
  language: 'en',
  voice: voice,
  usesDefaultVoice: usesDefaultVoice,
  place: place,
  chapters: <BookChapter>[
    for (var i = 0; i < chapters; i++)
      BookChapter(
        title: 'Chapter ${i + 1}',
        titleSpoken: false,
        firstSentence: i * 4,
        sentenceCount: 4,
      ),
  ],
  sentences: <BookSentence>[
    for (var i = 0; i < chapters * 4; i++) BookSentence(text: 'Sentence $i.', paragraph: i ~/ 2),
  ],
);

/// A book of one chapter with the [paragraphs], each given by its sentences. With [titleSpoken] the
/// first paragraph is the title.
ListeningBook bookOf(
  List<List<String>> paragraphs, {
  int id = 1,
  String chapter = 'Part 1',
  bool titleSpoken = false,
  String language = 'en',
  int place = 0,
}) => ListeningBook(
  id: id,
  title: 'Emma',
  language: language,
  voice: 0,
  usesDefaultVoice: false,
  place: place,
  chapters: <BookChapter>[
    BookChapter(
      title: chapter,
      titleSpoken: titleSpoken,
      firstSentence: 0,
      sentenceCount: paragraphs.fold(0, (count, paragraph) => count + paragraph.length),
    ),
  ],
  sentences: <BookSentence>[
    for (final (index, paragraph) in paragraphs.indexed)
      for (final text in paragraph) BookSentence(text: text, paragraph: index),
  ],
);

/// The bloc between fakes. The caller closes it.
ListeningBloc fakeListeningBloc({
  FakeListeningRepository? repository,
  IBookNarrator? narrator,
  FakeMediaControls? controls,
  ISoundSession? sound,
  double speed = 1,
}) => ListeningBloc(
  repository:
      repository ?? FakeListeningRepository([for (var id = 1; id < 10; id++) listeningBook(id)]),
  narrator: narrator ?? FakeNarrator(),
  controls: controls ?? FakeMediaControls(),
  sound: sound ?? FakeSoundSession(),
  speed: speed,
);

/// Narrates in silence: a sentence begins to sound, and is over, when the test says so.
///
/// It keeps to what the real one promises of [pauseAfterSentence]: given while playing or preparing,
/// the sentence of the state is read to its end, whether or not it sounds yet, and only then comes
/// the pause. A pause from outside, another voice, language, speed or folder leave the order as it
/// is; [jumpTo], [open], [pause] and [play] forget it, the last one also while playing.
///
/// `test/listening/listening_narrator_test.dart` compares it with the real one.
class FakeNarrator implements IBookNarrator {
  final StreamController<NarrationState> _states = StreamController<NarrationState>.broadcast(
    onCancel: () async {},
  );
  final StreamController<(int, Duration)> _lengths = StreamController<(int, Duration)>.broadcast(
    onCancel: () async {},
  );

  /// What was asked for, in order.
  final List<String> calls = <String>[];

  String? voices;
  List<String> sentences = const <String>[];
  int voice = 0;
  String language = 'na';
  double speed = 1;

  /// Whether it pauses once the current sentence is over.
  bool pausesAfterSentence = false;

  /// The sentences that began to sound, in order.
  final List<int> heard = <int>[];

  /// Whether the sentence of the state is made: playing it is shown at once, before it sounds.
  bool _isReady = false;

  /// Whether it has begun to sound, and so goes on after a pause.
  bool _hasSounded = false;

  bool get isListenedTo => _states.hasListener || _lengths.hasListener;

  int count(String call) => calls.where((made) => made == call).length;

  @override
  NarrationState state = const NarrationState(sentence: 0, status: NarrationStatus.paused);

  @override
  Stream<NarrationState> get states => _states.stream;

  @override
  Stream<(int, Duration)> get lengths => _lengths.stream;

  bool get _isWanted =>
      state.status == NarrationStatus.playing || state.status == NarrationStatus.preparing;

  @override
  void useVoices(String? directory) {
    if (directory == voices) return;
    voices = directory;
    if (directory == null) {
      pausesAfterSentence = false;
      if (_isWanted) show(state.sentence, NarrationStatus.paused);
    }
    _startOver();
  }

  /// What was made is of no use any more: the sentence is made again.
  void _startOver() {
    if (state.status == NarrationStatus.finished) return _standAt(state.sentence, state.status);
    _standAt(state.sentence, _isWanted ? NarrationStatus.preparing : NarrationStatus.paused);
  }

  /// Shows a sentence of which nothing is made.
  void _standAt(int sentence, NarrationStatus status) {
    _isReady = _hasSounded = false;
    show(sentences.isEmpty ? 0 : sentence.clamp(0, sentences.length - 1), status);
  }

  @override
  void open({
    required List<String> sentences,
    required int at,
    required int voice,
    required String language,
    required double speed,
  }) {
    calls.add('open');
    pausesAfterSentence = false;
    this
      ..sentences = sentences
      ..voice = voice
      ..language = language
      ..speed = speed;
    _standAt(at, NarrationStatus.paused);
  }

  @override
  void play() {
    calls.add('play');
    pausesAfterSentence = false;
    if (voices == null || sentences.isEmpty || _isWanted) return;
    if (state.status case NarrationStatus.finished || NarrationStatus.failed) {
      final fromTop = state.status == NarrationStatus.finished;
      return _standAt(fromTop ? 0 : state.sentence, NarrationStatus.preparing);
    }
    show(state.sentence, _isReady ? NarrationStatus.playing : NarrationStatus.preparing);
  }

  @override
  void pause() {
    calls.add('pause');
    pausesAfterSentence = false;
    if (_isWanted) show(state.sentence, NarrationStatus.paused);
  }

  @override
  void jumpTo(int sentence) {
    calls.add('jumpTo $sentence');
    pausesAfterSentence = false;
    _standAt(sentence, _isWanted ? NarrationStatus.preparing : NarrationStatus.paused);
  }

  @override
  void setVoice(int voice) {
    if (voice == this.voice) return;
    this.voice = voice;
    _startOver();
  }

  @override
  void setLanguage(String language) {
    if (language == this.language) return;
    this.language = language;
    _startOver();
  }

  @override
  void setSpeed(double speed) => this.speed = speed;

  @override
  void pauseAfterSentence() {
    calls.add('pauseAfterSentence');
    if (_isWanted) pausesAfterSentence = true;
  }

  @override
  Future<void> close() async {}

  /// The sentence it stands at is made and in the player, which has not started yet. The real one
  /// shows that as playing already.
  void ready() {
    _isReady = true;
    if (_isWanted) show(state.sentence, NarrationStatus.playing);
  }

  /// The sentence it stands at begins to sound, if it is to play at all.
  void sound() {
    if (!_isWanted) return;
    ready();
    if (!_hasSounded) heard.add(state.sentence);
    _hasSounded = true;
  }

  /// The sentence is over, or cannot be spoken when it did not sound yet. The next one sounds at once,
  /// unless it pauses there or is not made yet ([nextIsReady]).
  void end({bool nextIsReady = true}) {
    if (!_isWanted) return;
    final next = state.sentence + 1;
    if (next == sentences.length) {
      _standAt(state.sentence, NarrationStatus.finished);
    } else {
      _standAt(next, switch (nextIsReady) {
        _ when pausesAfterSentence => NarrationStatus.paused,
        true => NarrationStatus.playing,
        false => NarrationStatus.preparing,
      });
      _isReady = nextIsReady;
      if (nextIsReady) sound();
    }
    pausesAfterSentence = false;
  }

  /// The system pauses the sound by itself.
  void holdFromOutside() {
    if (_isWanted) show(state.sentence, NarrationStatus.paused);
  }

  void tellLength(int sentence, Duration length) => _lengths.add((sentence, length));

  void show(int sentence, NarrationStatus status) {
    final next = NarrationState(sentence: sentence, status: status);
    if (next == state) return;
    state = next;
    _states.add(next);
  }
}

/// Books in memory. What was saved is told in order: `1: 5`, `1: 11 finished`, `1: voice 3`.
class FakeListeningRepository implements IListeningRepository {
  FakeListeningRepository([List<ListeningBook> books = const <ListeningBook>[]])
    : books = <int, ListeningBook>{for (final book in books) book.id: book};

  final Map<int, ListeningBook> books;
  final List<int> opened = <int>[];
  final List<String> saved = <String>[];

  /// Holds every save of a place until completed.
  Completer<void>? saving;

  /// Holds every opening until completed.
  Completer<void>? opening;

  /// Fails every save while set.
  Exception? failure;

  @override
  Future<ListeningBook> open(int bookId) async {
    opened.add(bookId);
    await opening?.future;
    return books[bookId] ?? (throw const BookNotFoundException());
  }

  @override
  Future<void> savePlace(int bookId, int sentence, {bool finished = false}) async {
    if (failure case final Exception failure) throw failure;
    final place = '$bookId: $sentence${finished ? ' finished' : ''}';
    await saving?.future;
    saved.add(place);
  }

  @override
  Future<void> saveVoice(int bookId, int voice) async => saved.add('$bookId: voice $voice');
}

/// A lock screen without a device.
class FakeMediaControls implements IMediaControls {
  final StreamController<MediaButton> _buttons = StreamController<MediaButton>.broadcast(
    onCancel: () async {},
  );

  /// What is on show; `null` when nothing is.
  ({String title, String chapter, bool playing})? shown;
  int changes = 0;

  bool get isListenedTo => _buttons.hasListener;

  @override
  Stream<MediaButton> get buttons => _buttons.stream;

  void press(MediaButton button) => _buttons.add(button);

  @override
  Future<void> show({required String title, required String chapter, required bool playing}) async {
    changes++;
    shown = (title: title, chapter: chapter, playing: playing);
  }

  @override
  Future<void> hide() async {
    changes++;
    shown = null;
  }
}

/// The sound of a device, with calls the test makes.
class FakeSoundSession implements ISoundSession {
  final StreamController<SoundInterruption> _interruptions =
      StreamController<SoundInterruption>.broadcast(onCancel: () async {});

  /// Who sounds.
  final Set<SoundUser> users = <SoundUser>{};

  /// What was asked for, in order: `take book`.
  final List<String> calls = <String>[];

  /// Whether the sound can be had when nobody has taken it for a while.
  bool free = true;

  /// Whether what takes the sound for a while is a call, and so does not give it up.
  bool inCall = true;

  @override
  bool isInterrupted = false;

  bool get isListenedTo => _interruptions.hasListener;

  @override
  Stream<SoundInterruption> get interruptions => _interruptions.stream;

  void interrupt(SoundInterruption interruption) {
    isInterrupted = interruption == SoundInterruption.began;
    _interruptions.add(interruption);
  }

  @override
  Future<SoundGrant> take(SoundUser user) async {
    calls.add('take ${user.name}');
    if (isInterrupted && inCall) {
      users.add(user);
      return SoundGrant.later;
    }
    isInterrupted = false;
    if (!free) return SoundGrant.refused;
    users.add(user);
    return SoundGrant.granted;
  }

  @override
  void standBy(SoundUser user) {
    calls.add('standBy ${user.name}');
    users.remove(user);
  }

  @override
  Future<void> release(SoundUser user) async {
    calls.add('release ${user.name}');
    users.remove(user);
  }
}
