import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/_core/localization/generated/generated_localization.dart';
import 'package:anyaudiobook/_core/localization/localization.dart';
import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/telemetry/bloc_observer.dart';
import 'package:anyaudiobook/_core/widget/voice_button.dart';
import 'package:anyaudiobook/book_adding/data/book_file_picker.dart';
import 'package:anyaudiobook/initialization/data/initialization.dart';
import 'package:anyaudiobook/initialization/data/initialize_dependencies.dart';
import 'package:anyaudiobook/initialization/models/dependencies.dart';
import 'package:anyaudiobook/initialization/widget/app.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/listening/widgets/listening_tools.dart';
import 'package:anyaudiobook/listening/widgets/play_button.dart';
import 'package:anyaudiobook/listening/widgets/sentence_controls.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/media_controls.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/note_editing/widgets/note_editing_sheet.dart';
import 'package:anyaudiobook/notes/widgets/note_card.dart';
import 'package:anyaudiobook/notes/widgets/note_quote.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:anyaudiobook/voices/models/voice.dart';
import 'package:anyaudiobook/voices/widgets/voice_choice_screen.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:ui/ui.dart' show UiButton;

/// Where the files of the voices are fetched from: the app reads the same name. Not given, the app
/// would fetch them from the internet.
const String _voicesAddress = String.fromEnvironment('VOICE_BASE_URL');

/// The voice that is chosen: not the one a new install starts with.
const int _voice = 3;

/// The limit of a wait for sentences to be made and read: an emulator can take half a minute to make
/// one.
const Duration _timeToRead = Duration(minutes: 3);

const String _title = 'Quillhaven Ferry';

const List<String> _firstParagraph = <String>[
  'The ferry reached Quillhaven before dawn.',
  'Nobody waited on the pier.',
  'A lamp burned in the window of the harbour office.',
  'Its light lay on the wet stones like spilled honey.',
  'Somewhere behind the sheds a dog barked twice.',
  'Then the engine stopped, and the whole bay was quiet.',
];

const List<String> _secondParagraph = <String>[
  'Marta carried her heavy trunk up the slippery steps, one after another, and did not look back.',
  // Long enough to pause in it.
  'The door of the office stood open, and thin smoke rose from the chimney into the grey morning.',
  'On the table a kettle was still warm.',
  'Two cups stood beside it, and only one of them was empty.',
];

const List<String> _secondChapter = <String>[
  'In the morning the keeper came home.',
  'He had been fishing all night.',
];

final String _book =
    'Chapter 1\n\n${_firstParagraph.join(' ')}\n\n${_secondParagraph.join(' ')}\n\n'
    'Chapter 2\n\n${_secondChapter.join(' ')}\n';

/// What is read of it, in order.
const List<String> _sentences = <String>[
  'Chapter 1',
  ..._firstParagraph,
  ..._secondParagraph,
  'Chapter 2',
  ..._secondChapter,
];

const String _note = 'Zephyrine has the other key to this door.';

/// The app from its first launch to a book that is opened again, with the real pages, database,
/// engine and player. Nothing the app itself keeps in its folders and settings is read or changed;
/// plugins may write records of their own there. On a phone, a simulator or an emulator run it with
/// `--no-uninstall`, or the app is removed afterwards with all its books (docs/listening.md, "Tests").
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the first book is heard, noted in, and found again where it was left', (
    tester,
  ) async {
    if (_voicesAddress.isEmpty) {
      markTestSkipped(
        'No voices: give the address of a server with their files, '
        '--dart-define=VOICE_BASE_URL=http://... (docs/listening.md, "Tests")',
      );
      return;
    }
    final folder = _useOwnFolder();
    final app = _App(
      tester,
      // As the picker of a phone does, the test makes a copy for the app.
      book: File('${folder.path}/temporary/picked/$_title.txt')
        ..createSync(recursive: true)
        ..writeAsStringSync(_book),
    );

    // The first launch.
    await app.start();
    await app.until(() => app.shows(find.byType(VoiceChoiceScreen)), 'the choice of a voice');
    final words = app.words;
    final voice = voices[_voice].name(words);
    await app.tap(find.text(voice));
    await app.tap(find.text(words.voicesDownload(voiceMegabytes)));
    await app.until(() => app.shows(find.text(words.voicesOnTheWay(voice))), 'the download');
    await app.until(
      () => app.shows(find.text(words.libraryChooseFile)),
      'the voices',
      within: const Duration(minutes: 3),
    );

    // The book.
    await app.tap(find.text(words.libraryChooseFile));
    await app.until(() => app.shows(find.text(words.bookStartListening)), 'the book to check');
    expect(find.text(_title), findsWidgets);
    expect(find.text(words.bookChaptersFound(2)), findsOneWidget);
    final heard = app.hearing();
    await app.tap(find.text(words.bookStartListening));
    // When the fourth sentence begins, three were read to their ends.
    await app.until(() => heard.length > 3, 'three sentences', within: _timeToRead);
    expect(heard, _sentences.take(heard.length));
    expect(app.voicesAskedFor, <int>{_voice});
    await app.until(() => app.marked() == heard.last, 'the mark at the sentence that is read');

    // A paragraph on.
    heard.clear();
    await app.tap(
      find.descendant(
        of: find.byType(SentenceControls),
        matching: find.bySemanticsLabel(words.listeningNextParagraph),
      ),
    );
    await app.until(
      () => heard.contains(_secondParagraph.first),
      'the next paragraph',
      within: _timeToRead,
    );
    // Until the jump took effect the sentence before it may have ended. The end of the paragraph is
    // three sentences away: heard, it was the voice that came here by itself.
    expect(heard, isNot(contains(_firstParagraph.last)), reason: 'the button jumps');
    expect(heard.where((sentence) => !_firstParagraph.contains(sentence)), <String>[
      _secondParagraph.first,
    ]);
    expect(app.marked(), _secondParagraph.first);

    // A note.
    await app.tap(
      find.descendant(of: find.byType(ListeningTools), matching: find.text(words.note)),
    );
    final sheet = find.byType(NoteEditingSheet);
    final field = find.descendant(of: sheet, matching: find.byType(TextField));
    await app.until(() => app.shows(field), 'the sheet of the note');
    final quote = tester
        .widget<NoteQuote>(find.descendant(of: sheet, matching: find.byType(NoteQuote)))
        .quote;
    expect(quote, _secondParagraph.first);
    expect(app.status, NarrationStatus.paused);
    await tester.enterText(field, _note);
    // A low sheet, as over a keyboard, has a shorter button. It is off until there is a text.
    await app.tap(
      find.descendant(
        of: sheet,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is UiButton &&
              (widget.label == words.noteSave || widget.label == words.saveButton) &&
              widget.onPressed != null,
        ),
      ),
    );
    await app.until(() => sheet.evaluate().isEmpty, 'the end of the sheet');
    // The voice goes on by itself, and away from the sentence of the jump and of the note: only a
    // place that is saved while it reads is the one where it is left.
    await app.until(
      () => heard.contains(_secondParagraph[1]),
      'the sentence after the note',
      within: _timeToRead,
    );
    await app.tap(app.playButton(words.listeningPause));
    await app.until(() => app.shows(app.playButton(words.listeningPlay)), 'the pause');
    expect(app.status, NarrationStatus.paused);
    final left = app.marked();
    expect(left, heard.last);
    expect(left, isNot(quote));

    // The app is closed and opened again.
    await app.close();
    await app.start();
    await app.until(() => app.shows(find.byType(VoiceButton)), 'the library');
    expect(find.byType(VoiceChoiceScreen, skipOffstage: false), findsNothing);
    expect(find.text(_title), findsWidgets);
    await app.tap(find.text(words.notesTitle));
    await app.until(() => app.shows(find.byType(NoteCard)), 'the notes');
    final card = find.byType(NoteCard);
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.text(_note)), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text(quote)), findsOneWidget);
    await app.tap(find.text(words.libraryTitle).last);
    final heardAgain = app.hearing();
    await app.tap(find.byType(VoiceButton));
    // The first is told when the player is given it, the second only when it has played the first.
    await app.until(
      () => heardAgain.length > 1,
      'the second sentence in the book opened again',
      within: _timeToRead,
    );
    expect(heardAgain, _sentences.skip(_sentences.indexOf(left!)).take(heardAgain.length));
    expect(app.voicesAskedFor, <int>{_voice});
    await app.until(() => app.marked() == heardAgain.last, 'the mark in the book opened again');
  }, timeout: const Timeout(Duration(minutes: 20)));
}

/// Gives the app a new folder for all it keeps, and settings of its own, until the test ends.
Directory _useOwnFolder() {
  final folder = Directory('${Directory.systemTemp.path}/first_book_test');
  // Of a run that was killed.
  if (folder.existsSync()) folder.deleteSync(recursive: true);
  folder.createSync(recursive: true);
  final folders = PathProviderPlatform.instance;
  final settings = SharedPreferencesAsyncPlatform.instance;
  PathProviderPlatform.instance = _Folders(folder);
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  addTearDown(() {
    PathProviderPlatform.instance = folders;
    SharedPreferencesAsyncPlatform.instance = settings;
    folder.deleteSync(recursive: true);
  });
  return folder;
}

/// The folders of the system, all of them in [_folder]. Any that is not named here cannot be had.
final class _Folders extends PathProviderPlatform {
  _Folders(this._folder);

  final Directory _folder;

  String _within(String name) =>
      (Directory('${_folder.path}/$name')..createSync(recursive: true)).path;

  @override
  Future<String?> getApplicationSupportPath() async => _within('support');

  @override
  Future<String?> getTemporaryPath() async => _within('temporary');
}

/// The app as a user has it in hand.
final class _App {
  _App(this._tester, {required this._book}) {
    final transformer = Bloc.transformer;
    final observer = Bloc.observer;
    Bloc.transformer = sequential<Object?>();
    Bloc.observer = const AppBlocObserver();
    addTearDown(() async {
      await close();
      Bloc.transformer = transformer;
      Bloc.observer = observer;
    });
  }

  final WidgetTester _tester;

  /// What the system's file picker gives.
  final File _book;

  /// The service of the system behind the controls starts once in a process.
  final IMediaControls _controls = MediaControls(
    labels: () => const MediaLabels(
      channel: 'Listening',
      play: 'Play',
      pause: 'Pause',
      next: 'Next',
      previous: 'Previous',
    ),
  );

  /// The voices the engine was asked to speak with since the start.
  final Set<int> voicesAskedFor = <int>{};

  Dependencies? _running;
  StreamSubscription<Object?>? _hearing;

  Future<void> start() async {
    voicesAskedFor.clear();
    final dependencies = _running = await $initializeDependencies(
      steps: <String, InitializationStep>{
        ...initializationSteps,
        'Voices': voicesStep(downloader: _Downloader.new),
        'Book file picker': (dependencies) =>
            dependencies.bookFilePicker = BookFilePicker(openFile: (_) async => XFile(_book.path)),
        'Listening': listeningStep(
          volume: 0,
          controls: _controls,
          around: (maker) => _SpeechMaker(maker, voicesAskedFor),
        ),
      },
    );
    await _tester.pumpWidget(dependencies.inject(key: UniqueKey(), child: const App()));
  }

  /// Ends everything of the app that runs, as far as a process can that goes on.
  Future<void> close() async {
    final dependencies = _running;
    if (dependencies == null) return;
    _running = null;
    await _hearing?.cancel();
    await _tester.pumpWidget(const SizedBox());
    await $disposeApp(dependencies);
  }

  /// The words of the app, in the language of the device.
  GeneratedLocalization get words =>
      Localization.of(_tester.element(find.byType(AppNavigator).first));

  /// The large button of the player, while it is called [name].
  Finder playButton(String name) =>
      find.descendant(of: find.byType(PlayButton), matching: find.bySemanticsLabel(name));

  NarrationStatus get status => _running!.listeningBloc.state.data.status;

  /// The sentences that sound from now on, each once, in their order.
  List<String> hearing() {
    final heard = <String>[];
    var last = -1;
    _hearing = _running!.listeningBloc.stream.listen((state) {
      final data = state.data;
      if (data.status != NarrationStatus.playing || data.sentence == last) return;
      last = data.sentence;
      heard.add(data.book!.sentences[last].text);
    });
    return heard;
  }

  /// The sentence that is marked in the text on show.
  String? marked() {
    String? marked;
    final rows = find.descendant(of: find.byType(BookTextView), matching: find.byType(RichText));
    for (final row in rows.evaluate()) {
      (row.widget as RichText).text.visitChildren((span) {
        if (span case TextSpan(:final text?, semanticsLabel: _?)) marked = text.trim();
        return marked == null;
      });
    }
    return marked;
  }

  /// Whether [finder] finds something that can be touched.
  bool shows(Finder finder) => finder.hitTestable().evaluate().isNotEmpty;

  /// Waits until [isSo], no longer than [within].
  Future<void> until(
    bool Function() isSo,
    String what, {
    Duration within = const Duration(seconds: 30),
  }) async {
    final watch = Stopwatch()..start();
    while (!isSo()) {
      if (watch.elapsed > within) fail('$what did not come within $within');
      // A Mac whose display goes off meanwhile draws no frame, and the pump never ends.
      await _tester
          .pump(const Duration(milliseconds: 50))
          .timeout(within, onTimeout: () => fail('No frame came: $what. Is the display off?'));
    }
  }

  /// Taps the first of what [finder] finds, once it is there and in sight.
  Future<void> tap(Finder finder) async {
    await until(() => finder.evaluate().isNotEmpty, '$finder');
    await _tester.ensureVisible(finder.first);
    await until(() => shows(finder), '$finder in sight');
    await _tester.tap(finder.hitTestable().first);
    await _tester.pump();
  }
}

/// The app's own speech maker, with a note of the voices it was asked for.
final class _SpeechMaker implements ISpeechMaker {
  const _SpeechMaker(this._maker, this._voices);

  final ISpeechMaker _maker;
  final Set<int> _voices;

  @override
  Future<SpokenAudio> speak(String text, {required int voice, required String language}) {
    _voices.add(voice);
    return _maker.speak(text, voice: voice, language: language);
  }

  @override
  Future<void> close() => _maker.close();
}

/// Fetches the files from the server of the test, over a plain connection of its own. The one of the
/// app lets another part of the system or another isolate write them, which know only the app's real
/// folder.
final class _Downloader implements IFileDownloader {
  _Downloader(this._supportDirectory);

  final String _supportDirectory;

  @override
  Stream<int> download(Uri from, {required String to, required int bytes}) async* {
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(from)).close();
      if (response.statusCode != HttpStatus.ok) {
        throw FileDownloadRefusedException(response.statusCode);
      }
      final file = await File('$_supportDirectory/$to').create(recursive: true);
      final sink = file.openWrite();
      var done = 0;
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          yield done += chunk.length;
        }
      } finally {
        await sink.close();
      }
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> stop() async {}

  @override
  void handOver() {}

  @override
  void lookAgain() {}

  @override
  bool get hasRoom => true;
}
