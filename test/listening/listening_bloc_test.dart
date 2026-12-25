import 'dart:async';

import 'package:anyaudiobook/book_details/data/book_details_repository.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/models/sleep_timer.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/sound_session.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_listening.dart';

const String _voices = '/voices';

/// Keeps what the blocs report.
class _Observer extends BlocObserver {
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    errors.add(error);
  }
}

/// The bloc between fakes, in fake time.
class _Rig {
  _Rig(this.async, {int place = 0}) {
    repository = FakeListeningRepository([
      listeningBook(1, place: place),
      listeningBook(2, title: 'Persuasion', place: 6, voice: 5),
    ]);
    bloc = ListeningBloc(
      repository: repository,
      narrator: narrator,
      controls: controls,
      sound: sound,
      speed: 1.25,
    );
  }

  final FakeAsync async;
  final FakeNarrator narrator = FakeNarrator();
  final FakeMediaControls controls = FakeMediaControls();
  final FakeSoundSession sound = FakeSoundSession();
  late final FakeListeningRepository repository;
  late final ListeningBloc bloc;

  ListeningData get data => bloc.state.data;
  (int, NarrationStatus) get at => (data.sentence, data.status);

  void add(ListeningEvent event) {
    bloc.add(event);
    async.flushMicrotasks();
  }

  /// Opens a book with the voices there, and has its sentence sound.
  void playBook([int id = 1]) {
    add(const ListeningEvent.voicesChanged(_voices));
    add(ListeningEvent.open(id, play: true));
    sounds();
  }

  void sounds() {
    narrator.sound();
    async.flushMicrotasks();
  }

  /// The sentence that sounds ends.
  void ends([int times = 1]) {
    for (var i = 0; i < times; i++) {
      narrator.end();
      async.flushMicrotasks();
    }
  }

  void press(MediaButton button) {
    controls.press(button);
    async.flushMicrotasks();
  }

  void interrupt(SoundInterruption interruption) {
    sound.interrupt(interruption);
    async.flushMicrotasks();
  }
}

void main() {
  late _Observer observer;

  setUp(() {
    final (transformer, previous) = (Bloc.transformer, Bloc.observer);
    Bloc.transformer = sequential<Object?>();
    Bloc.observer = observer = _Observer();
    addTearDown(() {
      Bloc.transformer = transformer;
      Bloc.observer = previous;
    });
  });

  /// A test in fake time, at the end of which the bloc is closed.
  void listening(String name, void Function(_Rig rig) body, {int place = 0}) => test(
    name,
    () => fakeAsync((async) {
      final rig = _Rig(async, place: place);
      body(rig);
      unawaited(rig.bloc.close());
      async.flushMicrotasks();
    }),
  );

  group('a book', () {
    listening('opens at the saved sentence, paused, and is not on the lock screen', place: 5, (
      rig,
    ) {
      final states = <ListeningState>[];
      final subscription = rig.bloc.stream.listen(states.add);
      rig.add(const ListeningEvent.voicesChanged(_voices));
      states.clear();
      rig.add(const ListeningEvent.open(1));
      unawaited(subscription.cancel());

      expect(rig.at, (5, NarrationStatus.paused));
      expect(rig.data.book?.title, 'Emma');
      expect(rig.narrator.sentences, hasLength(12));
      expect(rig.narrator.speed, 1.25);
      expect(rig.controls.shown, isNull);
      expect(rig.repository.saved, isEmpty);
      expect(rig.sound.calls, isNot(contains('take book')));
      expect(states, [
        isA<Listening$ProcessingState>(),
        isA<Listening$SuccessfulState>(),
        isA<Listening$IdleState>(),
        // The narrator's own word on it.
        ...states.skip(3).map((_) => isA<Listening$IdleState>()),
      ]);
    });

    listening('opens and plays at a given sentence, which becomes its place', (rig) {
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..add(const ListeningEvent.open(1, sentence: 7, play: true));
      expect(rig.at, (7, NarrationStatus.preparing));
      expect(rig.repository.saved.last, '1: 7');
    });

    listening('that is open already goes on as it is', (rig) {
      rig
        ..playBook()
        ..ends(2)
        ..add(const ListeningEvent.open(1));
      expect(rig.at, (2, NarrationStatus.playing));
      expect(rig.repository.opened, [1]);

      rig.add(const ListeningEvent.open(1, sentence: 9));
      expect(rig.at, (9, NarrationStatus.preparing));

      rig
        ..add(const ListeningEvent.pause())
        ..add(const ListeningEvent.open(1, play: true));
      expect(rig.at, (9, NarrationStatus.preparing));
      expect(rig.repository.opened, [1]);
    });

    listening('gives way to a second one with its place saved', (rig) {
      rig
        ..playBook()
        ..ends(3);
      // Told by the narrator, and not yet heard by the bloc.
      rig.narrator.end();
      rig.add(const ListeningEvent.open(2));

      expect(rig.repository.saved.last, '1: 4');
      expect(rig.data.book?.id, 2);
      expect(rig.at, (6, NarrationStatus.paused));
      expect(rig.narrator.voice, 5);
      expect(rig.controls.shown, isNull);
      expect(rig.sound.users, isEmpty);
      // Nothing of the first one ends up in the second.
      rig.async.elapse(const Duration(minutes: 1));
      expect(rig.at, (6, NarrationStatus.paused));
      expect(rig.repository.saved.where((place) => place.startsWith('2')), isEmpty);
    });

    listening('is silent while a second one opens', (rig) {
      rig.playBook();
      rig.repository.opening = Completer<void>();
      rig.add(const ListeningEvent.open(2, play: true));
      expect(rig.narrator.state.status, NarrationStatus.paused);
      expect(rig.data.book, isNull);
      expect(rig.bloc.state, isA<Listening$ProcessingState>());
      rig.repository.opening!.complete();
      rig.async.flushMicrotasks();
      expect(rig.at, (6, NarrationStatus.preparing));
    });

    listening('is opened again only after its place is saved', (rig) {
      rig.playBook();
      rig.repository.saving = Completer<void>();
      rig
        ..ends(2)
        ..add(const ListeningEvent.close())
        ..add(const ListeningEvent.open(1));
      expect(rig.repository.opened, [1]);
      rig.repository.saving!.complete();
      rig.async.flushMicrotasks();
      expect(rig.repository.saved.last, '1: 2');
      expect(rig.repository.opened, [1, 1]);
    });

    listening('that is not there leaves no book open, and tells why', (rig) {
      final states = <ListeningState>[];
      final subscription = rig.bloc.stream.listen(states.add);
      rig
        ..playBook()
        ..add(const ListeningEvent.open(8, play: true));
      unawaited(subscription.cancel());
      expect(rig.data.book, isNull);
      expect(rig.data.status, NarrationStatus.paused);
      expect(states.whereType<Listening$ErrorState>().single.error, isA<BookNotFoundException>());
      expect(observer.errors, [isA<BookNotFoundException>()]);
      expect(rig.controls.shown, isNull);
      expect(rig.bloc.state, isA<Listening$IdleState>());
    });

    listening('closes: silent, saved, off the lock screen, the sound given back', (rig) {
      rig
        ..playBook()
        ..ends()
        ..add(const ListeningEvent.close());
      expect(rig.data.book, isNull);
      expect(rig.narrator.state.status, NarrationStatus.paused);
      expect(rig.narrator.sentences, isEmpty);
      expect(rig.repository.saved.last, '1: 1');
      expect(rig.controls.shown, isNull);
      expect(rig.sound.calls.last, 'release book');
    });

    listening('that is deleted stops at once; the deletion of another one does nothing', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.close(bookId: 2));
      expect(rig.at, (0, NarrationStatus.playing));
      rig.add(const ListeningEvent.close(bookId: 1));
      expect(rig.narrator.state.status, NarrationStatus.paused);
      expect(rig.data.book, isNull);
      expect(rig.controls.shown, isNull);
    });
  });

  group('the place', () {
    listening('is saved with every new sentence', (rig) {
      rig
        ..playBook()
        ..ends(3);
      expect(rig.repository.saved, ['1: 0', '1: 1', '1: 2', '1: 3']);
    });

    listening('is saved at a jump too, before anything sounds', (rig) {
      rig
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.jumpTo(8));
      expect(rig.at, (8, NarrationStatus.paused));
      expect(rig.repository.saved, ['1: 8']);
    });

    listening('at the end is the last sentence, finished; playing starts from the top', place: 11, (
      rig,
    ) {
      rig
        ..playBook()
        ..ends();
      expect(rig.at, (11, NarrationStatus.finished));
      expect(rig.repository.saved.last, '1: 11 finished');
      expect(rig.controls.shown?.playing, isFalse);

      rig.add(const ListeningEvent.play());
      expect(rig.at, (0, NarrationStatus.preparing));
      expect(rig.repository.saved.last, '1: 0');
    });

    listening('never holds up a button, and the last one stays', (rig) {
      rig.playBook();
      rig.repository.saving = Completer<void>();
      for (var i = 0; i < 10; i++) {
        rig.bloc.add(const ListeningEvent.nextSentence());
      }
      rig.async.flushMicrotasks();
      expect(rig.at, (10, NarrationStatus.preparing));

      rig.repository.saving!.complete();
      rig.async.flushMicrotasks();
      expect(rig.repository.saved.last, '1: 10');
      // The ones between were never written.
      expect(rig.repository.saved, hasLength(3));
    });

    listening('that cannot be saved is told, and playing goes on', (rig) {
      rig.playBook();
      rig.repository.failure = Exception('full');
      rig.ends();
      expect(observer.errors, hasLength(1));
      expect(rig.at, (1, NarrationStatus.playing));
      rig.repository.failure = null;
      rig.ends();
      expect(rig.repository.saved.last, '1: 2');
    });
  });

  group('moving', () {
    listening('by sentence and by paragraph crosses chapters and stops at the ends', (rig) {
      rig.add(const ListeningEvent.open(1));
      void go(ListeningEvent event, int target) {
        rig.add(event);
        expect(rig.at, (target, NarrationStatus.paused));
      }

      go(const ListeningEvent.previousSentence(), 0);
      go(const ListeningEvent.previousParagraph(), 0);
      expect(rig.narrator.calls, isNot(contains('jumpTo 0')));
      go(const ListeningEvent.nextSentence(), 1);
      go(const ListeningEvent.nextParagraph(), 2);
      go(const ListeningEvent.nextParagraph(), 4);
      go(const ListeningEvent.nextSentence(), 5);
      go(const ListeningEvent.previousParagraph(), 4);
      go(const ListeningEvent.previousParagraph(), 2);
      go(const ListeningEvent.jumpTo(11), 11);
      go(const ListeningEvent.nextSentence(), 11);
      go(const ListeningEvent.nextParagraph(), 11);
      expect(rig.narrator.count('jumpTo 11'), 1);
    });

    listening('without a book does nothing', (rig) {
      rig
        ..add(const ListeningEvent.nextSentence())
        ..add(const ListeningEvent.jumpTo(3))
        ..add(const ListeningEvent.play())
        ..add(const ListeningEvent.pause())
        ..press(MediaButton.play);
      expect(rig.narrator.calls, isEmpty);
      expect(observer.errors, isEmpty);
    });
  });

  group('the lock screen', () {
    listening('shows the book and the chapter from the first play on', (rig) {
      rig.playBook();
      expect(rig.controls.shown, (title: 'Emma', chapter: 'Chapter 1', playing: true));
      final changes = rig.controls.changes;
      rig.ends(3);
      expect(rig.controls.changes, changes);
      rig.ends();
      expect(rig.controls.shown, (title: 'Emma', chapter: 'Chapter 2', playing: true));
      rig.add(const ListeningEvent.pause());
      expect(rig.controls.shown, (title: 'Emma', chapter: 'Chapter 2', playing: false));
    });

    listening('has buttons: next and previous move one sentence', (rig) {
      rig
        ..playBook()
        ..press(MediaButton.next);
      expect(rig.at, (1, NarrationStatus.preparing));
      rig.press(MediaButton.previous);
      expect(rig.at, (0, NarrationStatus.preparing));
      rig.press(MediaButton.pause);
      expect(rig.at, (0, NarrationStatus.paused));
      rig.press(MediaButton.play);
      expect(rig.at, (0, NarrationStatus.preparing));
    });
  });

  listening('counts the jumps while the voice is wanted, which it begins later after', (rig) {
    rig
      ..playBook()
      ..ends(2);
    expect(rig.data.jumps, 0);
    rig
      ..add(const ListeningEvent.nextSentence())
      ..add(const ListeningEvent.jumpTo(8));
    expect(rig.data.jumps, 2);
    rig.narrator.show(9, NarrationStatus.preparing);
    rig.async.flushMicrotasks();
    expect(rig.data.jumps, 2);
    rig
      ..add(const ListeningEvent.pause())
      ..add(const ListeningEvent.nextSentence())
      ..add(const ListeningEvent.play());
    expect(rig.data.jumps, 2);
  });

  group('a call', () {
    listening('pauses what plays, and it goes on afterwards', (rig) {
      rig
        ..playBook()
        ..interrupt(SoundInterruption.began);
      expect(rig.at, (0, NarrationStatus.paused));
      // Android lets an app start its service again only from the front: it must stay in it.
      expect(rig.controls.shown?.playing, isTrue);
      expect(rig.sound.users, {SoundUser.book});
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.playing));
    });

    listening('pauses a sentence that is still being prepared, and after a jump', (rig) {
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..add(const ListeningEvent.open(1, play: true))
        ..add(const ListeningEvent.nextSentence());
      expect(rig.at, (1, NarrationStatus.preparing));
      rig.interrupt(SoundInterruption.began);
      expect(rig.at, (1, NarrationStatus.paused));
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (1, NarrationStatus.preparing));
    });

    listening('leaves a paused book paused', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.pause())
        ..interrupt(SoundInterruption.began)
        ..interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.paused));
    });

    listening('is not followed by playing after a pause during it', (rig) {
      rig
        ..playBook()
        ..interrupt(SoundInterruption.began)
        ..press(MediaButton.pause);
      expect(rig.controls.shown?.playing, isFalse);
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.paused));
    });

    listening('refuses the sound: the book still goes on after it', (rig) {
      rig
        ..playBook()
        ..interrupt(SoundInterruption.began)
        ..add(const ListeningEvent.play());
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.narrator.count('play'), 1);
      expect(rig.controls.shown?.playing, isTrue);
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.playing));
    });

    listening('lets a paused book wait for its end when Play is pressed', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.pause())
        ..interrupt(SoundInterruption.began)
        ..add(const ListeningEvent.play());
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.controls.shown?.playing, isTrue);
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.playing));
    });

    listening('whose end nobody will tell leaves the book paused', (rig) {
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..sound.free = false
        ..add(const ListeningEvent.open(1, play: true));
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.data.goesOnAfterCall, isFalse);
      expect(rig.controls.shown, isNull);
    });

    listening('after which the sound is refused pauses for good', (rig) {
      rig
        ..playBook()
        ..interrupt(SoundInterruption.began)
        ..sound.free = false
        ..interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.data.goesOnAfterCall, isFalse);
      expect(rig.controls.shown?.playing, isFalse);
      rig
        ..sound.free = true
        ..interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.paused));
    });

    for (final (name, before) in [('the first', false), ('a second', true)]) {
      listening('while $name book is opened to play is waited out', (rig) {
        if (before) {
          rig.playBook();
        } else {
          rig.add(const ListeningEvent.voicesChanged(_voices));
        }
        rig.repository.opening = Completer<void>();
        rig
          ..add(const ListeningEvent.open(2, play: true))
          ..interrupt(SoundInterruption.began);
        // Asked for before the opening: only who has the sound is told of a call.
        expect(rig.sound.calls.last, 'take book');
        rig.repository.opening!.complete();
        rig.async.flushMicrotasks();
        expect(rig.at, (6, NarrationStatus.paused));
        expect(rig.controls.shown, (title: 'Persuasion', chapter: 'Chapter 2', playing: true));
        rig.interrupt(SoundInterruption.over);
        expect(rig.at, (6, NarrationStatus.preparing));
      });
    }

    listening('that is over before the book is open is forgotten', (rig) {
      rig.playBook();
      rig.repository.opening = Completer<void>();
      rig
        ..add(const ListeningEvent.open(2, play: true))
        ..interrupt(SoundInterruption.began)
        ..interrupt(SoundInterruption.over);
      rig.repository.opening!.complete();
      rig.async.flushMicrotasks();
      expect(rig.at, (6, NarrationStatus.preparing));
    });

    listening('of another app that gave the sound back when asked does not pause', (rig) {
      rig.playBook();
      rig.sound.inCall = false;
      rig.repository.opening = Completer<void>();
      rig
        ..add(const ListeningEvent.open(2, play: true))
        ..interrupt(SoundInterruption.began);
      rig.repository.opening!.complete();
      rig.async.flushMicrotasks();
      // Nobody would tell it to go on.
      expect(rig.at, (6, NarrationStatus.preparing));
      expect(rig.narrator.count('play'), 2);
    });

    listening('headphones pulled out pause for good', (rig) {
      rig
        ..playBook()
        ..interrupt(SoundInterruption.lost);
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.controls.shown?.playing, isFalse);
      expect(rig.sound.users, isEmpty);
      rig.interrupt(SoundInterruption.over);
      expect(rig.at, (0, NarrationStatus.paused));
    });
  });

  group('the voices', () {
    listening('that are missing keep the book silent, and the sound with the others', (rig) {
      rig.add(const ListeningEvent.open(1, play: true));
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.data.hasVoices, isFalse);
      expect(rig.sound.calls, isNot(contains('take book')));
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..add(const ListeningEvent.play());
      expect(rig.at, (0, NarrationStatus.preparing));
    });

    listening('removed stop the sound at once', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.voicesChanged(null));
      expect(rig.at, (0, NarrationStatus.paused));
      expect(rig.narrator.voices, isNull);
      expect(rig.controls.shown, isNull);
      expect(rig.sound.users, isEmpty);
      expect(rig.sound.calls.last, 'release book');
    });
  });

  group('changes', () {
    listening('of the speed are for every book', (rig) {
      rig.add(const ListeningEvent.speedChanged(2));
      expect((rig.data.speed, rig.narrator.speed), (2, 2));
      rig.add(const ListeningEvent.open(1));
      expect(rig.narrator.speed, 2);
    });

    listening('of the voice are for this book, and saved', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.voiceChanged(8));
      expect((rig.data.book?.voice, rig.narrator.voice), (8, 8));
      expect(rig.at, (0, NarrationStatus.preparing));
      expect(rig.controls.shown?.playing, isTrue);
      expect(rig.repository.saved.last, '1: voice 8');
      rig.add(const ListeningEvent.defaultVoiceChanged(3));
      expect((rig.data.book?.voice, rig.narrator.voice), (8, 8));
    });

    listening('of the default voice reach a book without one of its own', (rig) {
      rig.repository.books[1] = listeningBook(1, usesDefaultVoice: true);
      rig
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.defaultVoiceChanged(3));
      expect((rig.data.book?.voice, rig.narrator.voice), (3, 3));
      expect(rig.data.book?.usesDefaultVoice, isTrue);
      expect(rig.repository.saved, isEmpty);
    });

    listening('of the details reach the open book only', (rig) {
      rig.playBook();
      ListeningEvent details(int id) => ListeningEvent.detailsChanged(
        id,
        title: 'Emma, again',
        language: 'fr',
        voice: 9,
        usesDefaultVoice: true,
      );
      rig.add(details(2));
      expect((rig.data.book?.title, rig.narrator.language), ('Emma', 'en'));
      rig.add(details(1));
      expect(rig.data.book?.title, 'Emma, again');
      expect((rig.narrator.language, rig.narrator.voice), ('fr', 9));
      expect(rig.controls.shown?.title, 'Emma, again');
    });

    listening('of the time left come from the lengths heard', (rig) {
      rig.playBook();
      final before = rig.data.lettersPerSecond;
      // 'Sentence 0.' has 11 letters.
      for (var i = 0; i < 200; i++) {
        rig.narrator.tellLength(0, const Duration(seconds: 2));
      }
      rig.async.flushMicrotasks();
      expect(before, greaterThan(10));
      expect(rig.data.lettersPerSecond, closeTo(5.5, .1));
      // Of another book, or of nothing.
      rig.narrator
        ..tellLength(400, const Duration(seconds: 2))
        ..tellLength(1, Duration.zero);
      rig.async.flushMicrotasks();
      expect(rig.data.lettersPerSecond, closeTo(5.5, .1));
      expect(observer.errors, isEmpty);
    });
  });

  group('the sleep timer', () {
    const quarter = SleepAfter(Duration(minutes: 15));

    for (final sheets in const [1, 2]) {
      listening('is over when $sheets notes are written in its last sentence', (rig) {
        rig
          ..playBook()
          ..add(const ListeningEvent.sleepTimerSet(quarter));
        rig.async.elapse(const Duration(minutes: 15));
        expect(rig.data.pausesAfterSentence, isTrue);
        for (var i = 0; i < sheets; i++) {
          rig.add(const ListeningEvent.waitForWriting());
        }
        expect(rig.data.isPlaying, isFalse);
        for (var i = 0; i < sheets; i++) {
          rig.add(const ListeningEvent.written());
        }
        expect(rig.data.isPlaying, isFalse);
        expect(rig.data.sleepTimer, isNull);
        // Asked for anew it is a new beginning.
        rig
          ..add(const ListeningEvent.play())
          ..sounds();
        rig.async.elapse(const Duration(hours: 1));
        expect(rig.data.isPlaying, isTrue);
      });
    }

    listening('goes on being due for a note written in the last sentence of the chapter', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.jumpTo(3))
        ..sounds();
      expect(rig.data.pausesAfterSentence, isTrue);
      rig
        ..add(const ListeningEvent.waitForWriting())
        ..add(const ListeningEvent.written())
        ..sounds();
      expect(rig.data.isPlaying, isTrue);
      expect(rig.data.pausesAfterSentence, isTrue);
    });

    listening('does not run while paused, then stops after the sentence, once', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 10));
      rig.add(const ListeningEvent.pause());
      rig.async.elapse(const Duration(hours: 1));
      expect(rig.data.sleepTimer, quarter);
      rig
        ..add(const ListeningEvent.play())
        ..sounds();
      rig.async.elapse(const Duration(minutes: 4, seconds: 59));
      expect(rig.narrator.count('pauseAfterSentence'), 0);
      rig.async.elapse(const Duration(seconds: 2));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
      expect(rig.at, (0, NarrationStatus.playing));

      rig.ends();
      expect(rig.at, (1, NarrationStatus.paused));
      expect(rig.repository.saved.last, '1: 1');
      expect(rig.data.sleepTimer, isNull);
      rig
        ..add(const ListeningEvent.play())
        ..sounds()
        ..ends(3);
      rig.async.elapse(const Duration(hours: 1));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
    });

    listening('switched off or set anew forgets the time before', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 14));
      rig.add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 14));
      rig.add(const ListeningEvent.sleepTimerSet(null));
      rig.async.elapse(const Duration(hours: 1));
      expect(rig.data.sleepTimer, isNull);
      expect(rig.narrator.count('pauseAfterSentence'), 0);
    });

    listening('at the end of the chapter stops after its last sentence', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..ends(2);
      expect(rig.narrator.count('pauseAfterSentence'), 0);
      rig.ends();
      expect(rig.at, (3, NarrationStatus.playing));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
      rig.ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });

    listening('set during the last sentence of the chapter counts for it', place: 3, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
    });

    listening('still stops when a jump follows the end of the time', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 16));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
      rig.add(const ListeningEvent.nextSentence());
      expect(rig.narrator.pausesAfterSentence, isTrue);
      rig
        ..sounds()
        ..ends();
      expect(rig.at, (2, NarrationStatus.paused));
    });

    /// The last sentence of the chapter, 3, is read from its start to its end, and then all is quiet.
    void expectLastSentenceRead(_Rig rig, {Duration start = const Duration(milliseconds: 100)}) {
      rig.narrator.heard.clear();
      expect(rig.at, (3, NarrationStatus.preparing));
      expect(rig.narrator.pausesAfterSentence, isTrue);
      rig.async.elapse(start);
      rig.sounds();
      rig.async.elapse(const Duration(seconds: 3));
      expect(rig.at, (3, NarrationStatus.playing));
      expect(rig.data.sleepTimer, isNotNull);
      rig.ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.narrator.heard, [3]);
      expect(rig.data.sleepTimer, isNull);
    }

    listening('set while paused on the last sentence lets Play read it', place: 3, (rig) {
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.play());
      expectLastSentenceRead(rig);
    });

    listening('lets Play read the last sentence after a pause and a step to it', place: 2, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.pause())
        ..add(const ListeningEvent.nextSentence())
        ..add(const ListeningEvent.play());
      expectLastSentenceRead(rig);
    });

    listening('lets the last sentence be read after a call that came before it', place: 2, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.nextSentence())
        ..interrupt(SoundInterruption.began);
      expect(rig.at, (3, NarrationStatus.paused));
      rig.interrupt(SoundInterruption.over);
      expectLastSentenceRead(rig);
    });

    listening('set just after a jump to the last sentence lets it be read', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.jumpTo(3))
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()));
      expectLastSentenceRead(rig);
    });

    listening('waits for a last sentence that is slow to start', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.jumpTo(3));
      expectLastSentenceRead(rig, start: const Duration(seconds: 5));
    });

    listening('that is up does not go along to another book', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 16));
      rig.add(const ListeningEvent.open(2, play: true));
      expect(rig.data.sleepTimer, isNull);
      expect(rig.narrator.pausesAfterSentence, isFalse);
      rig
        ..sounds()
        ..ends(2);
      expect(rig.at, (8, NarrationStatus.playing));
    });

    listening('goes along to another book with the time that is left', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 10));
      rig
        ..add(const ListeningEvent.open(2, play: true))
        ..sounds();
      expect(rig.data.sleepTimer, quarter);
      rig.async.elapse(const Duration(minutes: 4));
      expect(rig.narrator.pausesAfterSentence, isFalse);
      rig.async.elapse(const Duration(minutes: 2));
      expect(rig.narrator.pausesAfterSentence, isTrue);
    });

    listening('counts a last sentence that cannot be spoken as read', place: 3, (rig) {
      rig
        ..add(const ListeningEvent.voicesChanged(_voices))
        ..add(const ListeningEvent.open(1))
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.play())
        ..ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });

    listening('keeps its order through another voice and a pause by the system', place: 3, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.voiceChanged(8));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
      rig.narrator.holdFromOutside();
      rig.async.flushMicrotasks();
      expect(rig.data.sleepTimer, const SleepAtChapterEnd());
      rig.add(const ListeningEvent.play());
      expectLastSentenceRead(rig);
    });

    listening('does not run into the next chapter when its last sentence was too short', place: 2, (
      rig,
    ) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.nextSentence())
        ..sounds()
        ..ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });

    listening('does not stop the next evening after a pause at the end of the time', (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(quarter));
      rig.async.elapse(const Duration(minutes: 16));
      rig.add(const ListeningEvent.pause());
      expect(rig.data.sleepTimer, isNull);
      rig
        ..add(const ListeningEvent.play())
        ..sounds();
      rig.async.elapse(const Duration(minutes: 1));
      expect(rig.narrator.count('pauseAfterSentence'), 1);
    });

    listening('switched off during its last sentence lets the book go on', place: 3, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..add(const ListeningEvent.sleepTimerSet(null));
      expect(rig.narrator.pausesAfterSentence, isFalse);
      rig.ends();
      expect(rig.at, (4, NarrationStatus.playing));
      // And it was not read again.
      expect(rig.narrator.heard, [3, 4]);
      expect(rig.narrator.calls, isNot(contains('jumpTo 3')));
    });

    listening('switched off when the voice has just stopped leaves it so', place: 3, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()));
      rig.narrator.end();
      rig.add(const ListeningEvent.sleepTimerSet(null));
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });

    listening('that has just stopped the voice does not let a call start it again', place: 3, (
      rig,
    ) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()));
      // The call is told before the bloc has heard of the end of the sentence.
      rig.sound.interrupt(SoundInterruption.began);
      rig.narrator.end();
      rig
        ..async.flushMicrotasks()
        ..interrupt(SoundInterruption.over);
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });

    listening('waits for a call to end', place: 3, (rig) {
      rig
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAtChapterEnd()))
        ..interrupt(SoundInterruption.began);
      expect(rig.data.sleepTimer, const SleepAtChapterEnd());
      rig
        ..interrupt(SoundInterruption.over)
        ..sounds()
        ..ends();
      expect(rig.at, (4, NarrationStatus.paused));
      expect(rig.data.sleepTimer, isNull);
    });
  });

  test('closing waits for the last place to be saved', () async {
    final repository = FakeListeningRepository([listeningBook(1)]);
    final bloc = ListeningBloc(
      repository: repository,
      narrator: FakeNarrator(),
      controls: FakeMediaControls(),
      sound: FakeSoundSession(),
      speed: 1,
    )..add(const ListeningEvent.open(1));
    await pumpEventQueue();
    final saving = repository.saving = Completer<void>();
    bloc
      ..add(const ListeningEvent.jumpTo(3))
      ..add(const ListeningEvent.jumpTo(5));
    await pumpEventQueue();

    var closed = false;
    final closing = bloc.close().whenComplete(() => closed = true);
    await pumpEventQueue();
    expect(closed, isFalse);
    saving.complete();
    await closing;
    expect(repository.saved, ['1: 3', '1: 5']);
  });

  test('closing ends every subscription and timer', () {
    fakeAsync((async) {
      final rig = _Rig(async)
        ..playBook()
        ..add(const ListeningEvent.sleepTimerSet(SleepAfter(Duration(minutes: 15))));
      expect(rig.narrator.isListenedTo, isTrue);
      expect(rig.controls.isListenedTo, isTrue);
      expect(rig.sound.isListenedTo, isTrue);
      unawaited(rig.bloc.close());
      async.flushMicrotasks();
      expect(rig.narrator.isListenedTo, isFalse);
      expect(rig.controls.isListenedTo, isFalse);
      expect(rig.sound.isListenedTo, isFalse);
      expect(async.pendingTimers, isEmpty);
    });
  });
}
