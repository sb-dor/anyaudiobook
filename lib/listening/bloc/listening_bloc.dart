import 'dart:async';

import 'package:anyaudiobook/listening/data/listening_repository.dart';
import 'package:anyaudiobook/listening/data/place_writer.dart';
import 'package:anyaudiobook/listening/models/listening_book.dart';
import 'package:anyaudiobook/listening/models/sleep_countdown.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'listening_bloc.freezed.dart';

/// Events of [ListeningBloc].
@freezed
sealed class ListeningEvent with _$ListeningEvent {
  /// Opens a book at its saved place, or at [sentence], and closes the one before. A book that is
  /// open already goes on as it is.
  const factory ListeningEvent.open(int bookId, {int? sentence, @Default(false) bool play}) =
      _Listening$OpenEvent;

  /// Goes on reading; from the top after the end.
  const factory ListeningEvent.play() = _Listening$PlayEvent;

  const factory ListeningEvent.pause() = _Listening$PauseEvent;

  const factory ListeningEvent.nextSentence() = _Listening$NextSentenceEvent;

  const factory ListeningEvent.previousSentence() = _Listening$PreviousSentenceEvent;

  const factory ListeningEvent.nextParagraph() = _Listening$NextParagraphEvent;

  /// Goes to the start of the paragraph, or to the one before when already there.
  const factory ListeningEvent.previousParagraph() = _Listening$PreviousParagraphEvent;

  const factory ListeningEvent.jumpTo(int sentence) = _Listening$JumpToEvent;

  /// The speed for all books has changed.
  const factory ListeningEvent.speedChanged(double speed) = _Listening$SpeedChangedEvent;

  /// The listener gives the open book a voice of its own.
  const factory ListeningEvent.voiceChanged(int voice) = _Listening$VoiceChangedEvent;

  /// The voice of the books without one of their own has changed.
  const factory ListeningEvent.defaultVoiceChanged(int voice) = _Listening$DefaultVoiceChangedEvent;

  /// The details of the book [bookId] have been changed and stored.
  const factory ListeningEvent.detailsChanged(
    int bookId, {
    required String title,
    required String language,
    required int voice,
    required bool usesDefaultVoice,
  }) = _Listening$DetailsChangedEvent;

  /// The voices are in [directory] now; `null` when there are none on the device.
  const factory ListeningEvent.voicesChanged(String? directory) = _Listening$VoicesChangedEvent;

  /// Stops by itself later; `null` switches that off.
  const factory ListeningEvent.sleepTimerSet(SleepTimer? timer) = _Listening$SleepTimerSetEvent;

  /// Closes the book; with [bookId] only if it is that one.
  const factory ListeningEvent.close({int? bookId}) = _Listening$CloseEvent;

  /// The narrator does something else, or is somewhere else.
  const factory ListeningEvent.narrated() = _Listening$NarratedEvent;

  /// [sentence] turned out to be [length] long.
  const factory ListeningEvent.lengthHeard(int sentence, Duration length) =
      _Listening$LengthHeardEvent;

  /// A button outside the app was pressed.
  const factory ListeningEvent.buttonPressed(MediaButton button) = _Listening$ButtonPressedEvent;

  /// Something else took the sound, or gave it back.
  const factory ListeningEvent.interrupted(SoundInterruption interruption) =
      _Listening$InterruptedEvent;

  /// It is time to look at the sleep timer.
  const factory ListeningEvent.sleepDue() = _Listening$SleepDueEvent;
}

/// The open book and what the voice does with it.
@freezed
abstract class ListeningData with _$ListeningData {
  const factory ListeningData({
    /// `null` when none is open.
    required ListeningBook? book,

    /// The sentence that is read, or will be.
    required int sentence,
    required NarrationStatus status,

    /// One for all books.
    required double speed,

    /// As it was chosen; `null` when it is off, and after it has stopped the voice.
    required SleepTimer? sleepTimer,

    /// How fast this voice reads at speed 1: an estimate that gets better with every sentence.
    required double lettersPerSecond,

    /// Whether the voices are on the device: without them nothing plays.
    required bool hasVoices,

    /// Whether a call has paused the voice, which goes on after it.
    required bool goesOnAfterCall,

    /// Whether the narrator has been told to pause after this sentence.
    required bool pausesAfterSentence,

    /// Whether the book has played since it was opened, and so is on the lock screen.
    required bool onLockScreen,
  }) = _ListeningData;

  const ListeningData._();

  factory ListeningData.empty({required double speed}) => ListeningData(
    book: null,
    sentence: 0,
    status: NarrationStatus.paused,
    speed: speed,
    sleepTimer: null,
    lettersPerSecond: _usualLettersPerSecond,
    hasVoices: false,
    goesOnAfterCall: false,
    pausesAfterSentence: false,
    onLockScreen: false,
  );

  /// Whether the listener has asked for the voice, also while a sentence is being prepared.
  bool get isPlaying => status == NarrationStatus.playing || status == NarrationStatus.preparing;
}

/// States of [ListeningBloc].
@freezed
sealed class ListeningState with _$ListeningState {
  /// Nothing is being opened. The voice may be reading: see [ListeningData.status].
  const factory ListeningState.idle({required ListeningData data}) = Listening$IdleState;

  /// A book is being opened.
  const factory ListeningState.processing({required ListeningData data}) =
      Listening$ProcessingState;

  /// The book is open.
  const factory ListeningState.successful({required ListeningData data}) =
      Listening$SuccessfulState;

  /// The book could not be opened: none is.
  const factory ListeningState.error({required ListeningData data, required Object error}) =
      Listening$ErrorState;
}

/// Measured with English sentences; the lengths of the book's own ones correct it.
const double _usualLettersPerSecond = 13;

/// How much speech outweighs the estimate from before.
const Duration _speechToTrust = Duration(minutes: 1);

/// How long a sentence that was just given to the player may take to sound.
const Duration _timeToStart = Duration(milliseconds: 400);

/// Listening to a book: for the whole app, as the voice goes on behind every screen.
///
/// The narrator is the one that knows where the voice is. The bloc looks at its state and never at
/// what an event says about it: such an event may be about the book before.
final class ListeningBloc extends Bloc<ListeningEvent, ListeningState> {
  ListeningBloc({
    required this._repository,
    required this._narrator,
    required this._controls,
    required this._sound,
    required double speed,
  }) : super(ListeningState.idle(data: ListeningData.empty(speed: speed))) {
    on<ListeningEvent>(
      (event, emit) => switch (event) {
        final _Listening$OpenEvent event => _listening$OpenEvent(event, emit),
        final _Listening$PlayEvent event => _listening$PlayEvent(event, emit),
        final _Listening$PauseEvent event => _listening$PauseEvent(event, emit),
        final _Listening$NextSentenceEvent event => _listening$NextSentenceEvent(event, emit),
        final _Listening$PreviousSentenceEvent event => _listening$PreviousSentenceEvent(
          event,
          emit,
        ),
        final _Listening$NextParagraphEvent event => _listening$NextParagraphEvent(event, emit),
        final _Listening$PreviousParagraphEvent event => _listening$PreviousParagraphEvent(
          event,
          emit,
        ),
        final _Listening$JumpToEvent event => _listening$JumpToEvent(event, emit),
        final _Listening$SpeedChangedEvent event => _listening$SpeedChangedEvent(event, emit),
        final _Listening$VoiceChangedEvent event => _listening$VoiceChangedEvent(event, emit),
        final _Listening$DefaultVoiceChangedEvent event => _listening$DefaultVoiceChangedEvent(
          event,
          emit,
        ),
        final _Listening$DetailsChangedEvent event => _listening$DetailsChangedEvent(event, emit),
        final _Listening$VoicesChangedEvent event => _listening$VoicesChangedEvent(event, emit),
        final _Listening$SleepTimerSetEvent event => _listening$SleepTimerSetEvent(event, emit),
        final _Listening$CloseEvent event => _listening$CloseEvent(event, emit),
        final _Listening$NarratedEvent event => _listening$NarratedEvent(event, emit),
        final _Listening$LengthHeardEvent event => _listening$LengthHeardEvent(event, emit),
        final _Listening$ButtonPressedEvent event => _listening$ButtonPressedEvent(event, emit),
        final _Listening$InterruptedEvent event => _listening$InterruptedEvent(event, emit),
        final _Listening$SleepDueEvent event => _listening$SleepDueEvent(event, emit),
      },
    );
    _subscriptions = <StreamSubscription<void>>[
      _narrator.states.listen((_) => add(const ListeningEvent.narrated())),
      _narrator.lengths.listen((told) => add(ListeningEvent.lengthHeard(told.$1, told.$2))),
      _controls.buttons.listen((button) => add(ListeningEvent.buttonPressed(button))),
      _sound.interruptions.listen((told) => add(ListeningEvent.interrupted(told))),
    ];
  }

  final IListeningRepository _repository;
  final IBookNarrator _narrator;
  final IMediaControls _controls;
  final ISoundSession _sound;
  late final List<StreamSubscription<void>> _subscriptions;
  late final PlaceWriter _places = PlaceWriter(save: _repository.savePlace, onError: addError);
  late final SleepCountdown _countdown = SleepCountdown(
    onOver: () => add(const ListeningEvent.sleepDue()),
  );

  /// Runs while a sentence starts to sound that the sleep timer has to stop after.
  Timer? _starting;

  /// Opens a book.
  Future<void> _listening$OpenEvent(
    _Listening$OpenEvent event,
    Emitter<ListeningState> emit,
  ) async {
    if (state.data.book?.id == event.bookId) {
      if (event.sentence case final sentence?) _jump(sentence, emit);
      if (event.play) await _play(emit);
      return;
    }
    try {
      emit(ListeningState.processing(data: _letGo()));
      // The book may be the one that was just let go.
      await _places.done;
      final book = await _repository.open(event.bookId);
      _narrator.open(
        sentences: <String>[for (final sentence in book.sentences) sentence.text],
        at: (event.sentence ?? book.place).clamp(0, book.sentences.length - 1),
        voice: book.voice,
        language: book.language,
        speed: state.data.speed,
      );
      emit(
        ListeningState.successful(
          data: _followed(state.data.copyWith(book: book, sentence: book.place)),
        ),
      );
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ListeningState.error(data: state.data, error: error));
    } finally {
      emit(ListeningState.idle(data: state.data));
    }
    if (event.play && state.data.book != null) {
      await _play(emit);
    } else {
      await _sound.release(SoundUser.book);
    }
  }

  /// Goes on reading.
  Future<void> _listening$PlayEvent(_Listening$PlayEvent event, Emitter<ListeningState> emit) =>
      _play(emit);

  /// Pauses.
  Future<void> _listening$PauseEvent(
    _Listening$PauseEvent event,
    Emitter<ListeningState> emit,
  ) async => _pause(emit);

  /// Goes to the next sentence.
  Future<void> _listening$NextSentenceEvent(
    _Listening$NextSentenceEvent event,
    Emitter<ListeningState> emit,
  ) async => _move((book, from) => from + 1, emit);

  /// Goes to the previous sentence.
  Future<void> _listening$PreviousSentenceEvent(
    _Listening$PreviousSentenceEvent event,
    Emitter<ListeningState> emit,
  ) async => _move((book, from) => from - 1, emit);

  /// Goes to the next paragraph.
  Future<void> _listening$NextParagraphEvent(
    _Listening$NextParagraphEvent event,
    Emitter<ListeningState> emit,
  ) async => _move((book, from) => book.nextParagraph(from), emit);

  /// Goes to the start of the paragraph, or to the previous one.
  Future<void> _listening$PreviousParagraphEvent(
    _Listening$PreviousParagraphEvent event,
    Emitter<ListeningState> emit,
  ) async => _move((book, from) => book.previousParagraph(from), emit);

  /// Goes to a sentence.
  Future<void> _listening$JumpToEvent(
    _Listening$JumpToEvent event,
    Emitter<ListeningState> emit,
  ) async => _jump(event.sentence, emit);

  /// Changes the speed.
  Future<void> _listening$SpeedChangedEvent(
    _Listening$SpeedChangedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    _narrator.setSpeed(event.speed);
    emit(ListeningState.idle(data: state.data.copyWith(speed: event.speed)));
  }

  /// Changes the voice of the open book, and stores it.
  Future<void> _listening$VoiceChangedEvent(
    _Listening$VoiceChangedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final book = state.data.book;
    if (book == null) return;
    _look(_repository.saveVoice(book.id, event.voice));
    _changeBook(
      book.withDetails(
        title: book.title,
        language: book.language,
        voice: event.voice,
        usesDefaultVoice: false,
      ),
      emit,
    );
  }

  /// Changes the voice of the open book if it has none of its own.
  Future<void> _listening$DefaultVoiceChangedEvent(
    _Listening$DefaultVoiceChangedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final book = state.data.book;
    if (book == null || !book.usesDefaultVoice) return;
    _changeBook(
      book.withDetails(
        title: book.title,
        language: book.language,
        voice: event.voice,
        usesDefaultVoice: true,
      ),
      emit,
    );
  }

  /// Takes over the new details of the open book.
  Future<void> _listening$DetailsChangedEvent(
    _Listening$DetailsChangedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final book = state.data.book;
    if (book == null || book.id != event.bookId) return;
    _changeBook(
      book.withDetails(
        title: event.title,
        language: event.language,
        voice: event.voice,
        usesDefaultVoice: event.usesDefaultVoice,
      ),
      emit,
    );
  }

  /// Takes the voices that have arrived, or does without those that were removed.
  Future<void> _listening$VoicesChangedEvent(
    _Listening$VoicesChangedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final hasVoices = event.directory != null;
    _narrator.useVoices(event.directory);
    final data = state.data.copyWith(hasVoices: hasVoices);
    _follow(
      hasVoices
          ? data
          // A Play button on the lock screen would do nothing.
          : data.copyWith(goesOnAfterCall: false, pausesAfterSentence: false, onLockScreen: false),
      emit,
    );
  }

  /// Sets the sleep timer, or switches it off.
  Future<void> _listening$SleepTimerSetEvent(
    _Listening$SleepTimerSetEvent event,
    Emitter<ListeningState> emit,
  ) async {
    _starting?.cancel();
    _countdown.set(switch (event.timer) {
      SleepAfter(:final duration) => duration,
      SleepAtChapterEnd() || null => null,
    });
    final data = state.data;
    final set = data.copyWith(sleepTimer: event.timer);
    if (data.pausesAfterSentence && !_isTimeToSleep(set)) {
      // The narrator forgets the pause only with a jump: the sentence is read again.
      _narrator.jumpTo(data.sentence);
      return _follow(set.copyWith(pausesAfterSentence: false), emit);
    }
    _follow(set, emit);
  }

  /// Closes the book.
  Future<void> _listening$CloseEvent(
    _Listening$CloseEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final book = state.data.book;
    if (book == null || (event.bookId ?? book.id) != book.id) return;
    _countdown.set(null);
    emit(ListeningState.idle(data: _letGo().copyWith(sleepTimer: null)));
    await _sound.release(SoundUser.book);
  }

  /// Looks at what the narrator does.
  Future<void> _listening$NarratedEvent(
    _Listening$NarratedEvent event,
    Emitter<ListeningState> emit,
  ) async => _follow(state.data, emit);

  /// Corrects the estimate of the time.
  Future<void> _listening$LengthHeardEvent(
    _Listening$LengthHeardEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final _Listening$LengthHeardEvent(:sentence, :length) = event;
    final data = state.data;
    final sentences = data.book?.sentences ?? const <BookSentence>[];
    if (sentence >= sentences.length || length <= Duration.zero) return;
    final weight = length.inMicroseconds / (length.inMicroseconds + _speechToTrust.inMicroseconds);
    final heard =
        sentences[sentence].text.length * Duration.microsecondsPerSecond / length.inMicroseconds;
    final estimate = data.lettersPerSecond + (heard - data.lettersPerSecond) * weight;
    emit(ListeningState.idle(data: data.copyWith(lettersPerSecond: estimate)));
  }

  /// Does what the button is for.
  Future<void> _listening$ButtonPressedEvent(
    _Listening$ButtonPressedEvent event,
    Emitter<ListeningState> emit,
  ) async => switch (event.button) {
    MediaButton.play => await _play(emit),
    MediaButton.pause => _pause(emit),
    MediaButton.next => _move((book, from) => from + 1, emit),
    MediaButton.previous => _move((book, from) => from - 1, emit),
  };

  /// Is silent during a call, and goes on after it.
  Future<void> _listening$InterruptedEvent(
    _Listening$InterruptedEvent event,
    Emitter<ListeningState> emit,
  ) async {
    final data = state.data;
    switch (event.interruption) {
      case SoundInterruption.began:
        if (!data.isPlaying) return;
        _narrator.pause();
        _follow(data.copyWith(goesOnAfterCall: true, pausesAfterSentence: false), emit);
      case SoundInterruption.over:
        if (data.goesOnAfterCall) await _play(emit);
      case SoundInterruption.lost:
        if (data.isPlaying || data.goesOnAfterCall) _pause(emit);
    }
  }

  /// Has the voice stop after this sentence, if it is still time to.
  Future<void> _listening$SleepDueEvent(
    _Listening$SleepDueEvent event,
    Emitter<ListeningState> emit,
  ) async => _follow(state.data, emit);

  Future<void> _play(Emitter<ListeningState> emit) async {
    final data = state.data;
    if (data.book == null || !data.hasVoices || data.isPlaying) return;
    // Before the first sentence is ready: a call is told only to who has the sound.
    // Refused, a book that waits for the end of a call waits on.
    if (!await _sound.take(SoundUser.book)) return;
    _narrator.play();
    _follow(data.copyWith(goesOnAfterCall: false), emit);
  }

  void _pause(Emitter<ListeningState> emit) {
    final data = state.data;
    if (data.book == null) return;
    _narrator.pause();
    // The time was up. Listening again, perhaps the next day, is a new beginning.
    final slept = _countdown.isOver;
    if (slept) _countdown.set(null);
    _follow(
      data.copyWith(
        goesOnAfterCall: false,
        pausesAfterSentence: false,
        sleepTimer: slept ? null : data.sleepTimer,
      ),
      emit,
    );
  }

  /// Goes where [target] says from the current sentence; nowhere at the ends of the book.
  void _move(int Function(ListeningBook book, int from) target, Emitter<ListeningState> emit) {
    final data = state.data;
    final book = data.book;
    if (book == null) return;
    final sentence = target(book, data.sentence).clamp(0, book.sentences.length - 1);
    if (sentence != data.sentence) _jump(sentence, emit);
  }

  void _jump(int sentence, Emitter<ListeningState> emit) {
    if (state.data.book == null) return;
    _narrator.jumpTo(sentence);
    // The narrator has forgotten the pause: it is told again when the new sentence sounds.
    _follow(state.data.copyWith(pausesAfterSentence: false), emit, jumped: true);
  }

  void _changeBook(ListeningBook book, Emitter<ListeningState> emit) {
    _narrator
      ..setVoice(book.voice)
      ..setLanguage(book.language);
    _follow(state.data.copyWith(book: book), emit);
  }

  void _follow(ListeningData data, Emitter<ListeningState> emit, {bool jumped = false}) =>
      emit(ListeningState.idle(data: _followed(data, jumped: jumped)));

  /// [data] with the narrator's word on where the voice is, and all that comes with it: the place is
  /// saved, the sleep timer looked at, the lock screen changed and the sound shared.
  ListeningData _followed(ListeningData data, {bool jumped = false}) {
    final book = data.book;
    if (book == null) return data;
    final NarrationState(:sentence, :status) = _narrator.state;
    var next = data.copyWith(sentence: sentence, status: status);
    final finished = status == NarrationStatus.finished;
    if (sentence != data.sentence ||
        finished != (data.status == NarrationStatus.finished) ||
        // Playing again from the top of a finished book.
        (!data.isPlaying && next.isPlaying)) {
      _places.write(book.id, sentence, finished: finished);
    }
    // By itself, and not because of a jump.
    final leftChapter =
        !jumped &&
        data.isPlaying &&
        sentence > data.sentence &&
        book.chapterOf(sentence) != book.chapterOf(data.sentence);
    next = _sleepLookedAt(next, leftChapter: leftChapter, wasPlaying: data.status == status);
    next = next.copyWith(onLockScreen: next.onLockScreen || next.isPlaying);
    _showOnLockScreen(next);
    if (_sounds(state.data) && !_sounds(next)) _sound.standBy(SoundUser.book);
    return next;
  }

  /// [data] after the sleep timer has had its say. [wasPlaying] tells that the sentence is not one
  /// that was only just given to the player.
  ListeningData _sleepLookedAt(
    ListeningData data, {
    required bool leftChapter,
    required bool wasPlaying,
  }) {
    if (data.status != NarrationStatus.playing) _countdown.hold();
    if (!data.isPlaying) {
      _starting?.cancel();
      if (!data.pausesAfterSentence) return data;
      // The narrator has paused as it was told.
      return _asleep(data);
    }
    if (data.pausesAfterSentence || data.sleepTimer == null) return data;
    if (leftChapter && data.sleepTimer is SleepAtChapterEnd) {
      // Its last sentence could not be spoken, or was over before it was seen to sound.
      _narrator.pause();
      return _asleep(data.copyWith(status: NarrationStatus.paused));
    }
    if (data.status != NarrationStatus.playing) return data;
    _countdown.run();
    if (!_isTimeToSleep(data)) return data;
    _starting?.cancel();
    if (!wasPlaying) {
      // Told before the sentence sounds, the narrator would pause at once.
      _starting = Timer(_timeToStart, () => add(const ListeningEvent.sleepDue()));
      return data;
    }
    _narrator.pauseAfterSentence();
    return data.copyWith(pausesAfterSentence: true);
  }

  ListeningData _asleep(ListeningData data) {
    _countdown.set(null);
    return data.copyWith(sleepTimer: null, pausesAfterSentence: false);
  }

  /// Whether the voice is to stop after the sentence it reads.
  bool _isTimeToSleep(ListeningData data) => switch (data.sleepTimer) {
    SleepAfter() => _countdown.isOver,
    SleepAtChapterEnd() => data.book?.endsChapter(data.sentence) ?? false,
    null => false,
  };

  /// Whether the book has the sound of the device, or waits for it during a call.
  bool _sounds(ListeningData data) => data.isPlaying || data.goesOnAfterCall;

  /// Silences the open book and saves its place. The data is that of no book.
  ListeningData _letGo() {
    final data = _followed(state.data);
    _starting?.cancel();
    _countdown.hold();
    _narrator.open(sentences: const <String>[], at: 0, voice: 0, language: 'na', speed: data.speed);
    final none = data.copyWith(
      book: null,
      sentence: 0,
      status: NarrationStatus.paused,
      sleepTimer: data.sleepTimer is SleepAfter ? data.sleepTimer : null,
      goesOnAfterCall: false,
      pausesAfterSentence: false,
      onLockScreen: false,
    );
    _showOnLockScreen(none);
    return none;
  }

  /// Changes the controls outside the app from what the state says to what [next] does.
  void _showOnLockScreen(ListeningData next) {
    final shown = _lockScreen(next);
    if (shown == _lockScreen(state.data)) return;
    _look(
      shown == null
          ? _controls.hide()
          : _controls.show(title: shown.title, chapter: shown.chapter, playing: shown.playing),
    );
  }

  ({String title, String chapter, bool playing})? _lockScreen(ListeningData data) {
    final book = data.book;
    if (book == null || !data.onLockScreen) return null;
    return (
      title: book.title,
      chapter: book.chapters[book.chapterOf(data.sentence)].title,
      // Also during a call: Android would not let the app back into the foreground after it.
      playing: _sounds(data),
    );
  }

  /// Lets [work] go on by itself, and tells of its failure.
  void _look(Future<void> work) => unawaited(work.onError<Object>(addError));

  /// Waits for the last place to be saved, on purpose against "no I/O in close" (docs/rules/bloc.md):
  /// the database is closed after this.
  @override
  Future<void> close() async {
    _starting?.cancel();
    _countdown.hold();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    final ListeningData(:book, :sentence) = state.data;
    final NarrationState(sentence: last, :status) = _narrator.state;
    if (book != null && last != sentence) {
      _places.write(book.id, last, finished: status == NarrationStatus.finished);
    }
    await _places.done;
    await super.close();
  }
}
