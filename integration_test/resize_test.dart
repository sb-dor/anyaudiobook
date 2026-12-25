import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/_core/navigation/app_navigator.dart';
import 'package:anyaudiobook/_core/navigation/app_pages.dart';
import 'package:anyaudiobook/library/widgets/library_screen.dart';
import 'package:anyaudiobook/listening/bloc/listening_bloc.dart';
import 'package:anyaudiobook/listening/widgets/book_text_view.dart';
import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/book_narrator.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/narration/data/work_activity.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show Bloc, BlocObserver;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/book_text.dart';
import '../test/helpers/fake_library.dart';
import '../test/helpers/fake_listening.dart';
import '../test/helpers/fake_voice_download.dart';
import '../test/helpers/pump_app.dart';

const Duration _sentence = Duration(milliseconds: 700);

/// Says every sentence as silence of the same length.
class _SilentSpeechMaker implements ISpeechMaker {
  _SilentSpeechMaker(this._folder);

  final Directory _folder;
  int _files = 0;

  @override
  Future<SpokenAudio> speak(String text, {required int voice, required String language}) async {
    const rate = 44100;
    final dataBytes = _sentence.inMilliseconds * rate ~/ 1000 * 2;
    final bytes = Uint8List(44 + dataBytes)
      ..setAll(0, 'RIFF'.codeUnits)
      ..setAll(8, 'WAVEfmt '.codeUnits)
      ..setAll(36, 'data'.codeUnits);
    ByteData.sublistView(bytes)
      ..setUint32(4, 36 + dataBytes, Endian.little)
      ..setUint32(16, 16, Endian.little)
      ..setUint16(20, 1, Endian.little)
      ..setUint16(22, 1, Endian.little)
      ..setUint32(24, rate, Endian.little)
      ..setUint32(28, rate * 2, Endian.little)
      ..setUint16(32, 2, Endian.little)
      ..setUint16(34, 16, Endian.little)
      ..setUint32(40, dataBytes, Endian.little);
    final file = File('${_folder.path}/${_files++}.wav');
    await file.writeAsBytes(bytes);
    return SpokenAudio(path: file.path, length: _sentence);
  }

  @override
  Future<void> close() async {}
}

/// Tells what is sent to the bloc of the player.
class _Events extends BlocObserver {
  final List<String> sent = <String>[];

  @override
  void onEvent(Bloc<Object?, Object?> bloc, Object? event) {
    super.onEvent(bloc, event);
    if (bloc is ListeningBloc) sent.add('$event');
  }
}

/// The real narrator and the real player go on, sentence by sentence, while the window changes as a
/// foldable that is closed and opened.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the voice reads on while the window changes', (tester) async {
    final folder = Directory.systemTemp.createTempSync('resize_test');
    final player = AudioPlayer();
    await player.setVolume(0);
    final errors = <Object>[];
    final output = AudioOutput(player: player, onError: (error, _) => errors.add(error));
    final narrator = BookNarrator(
      output: output,
      speechMaker: (_) => _SilentSpeechMaker(folder),
      activity: const WorkActivity(),
      onError: (error, _) => errors.add(error),
    );
    addTearDown(() async {
      await narrator.close();
      await output.close();
      folder.deleteSync(recursive: true);
    });

    setWindow(tester, const Size(951, 669));
    await pumpApp(
      tester,
      library: FakeLibraryRepository([libraryBook(1)]),
      voices: FakeVoiceDownloadRepository(directory: '/voices'),
      narrator: narrator,
      listening: FakeListeningRepository([listeningBook(1, chapters: 60, place: 101)]),
    );
    AppNavigator.rootOf(
      tester.element(find.byType(LibraryScreen, skipOffstage: false)),
    )!.show(ListeningPage(1, play: true));

    Future<void> reads(int sentence) async {
      final watch = Stopwatch()..start();
      while (narrator.state.sentence < sentence ||
          narrator.state.status != NarrationStatus.playing) {
        expect(watch.elapsed, lessThan(const Duration(seconds: 20)), reason: '${narrator.state}');
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await reads(102);
    final text = find.byType(BookTextView);
    final state = tester.state(text);
    final events = _Events();
    final observer = Bloc.observer;
    Bloc.observer = events;
    addTearDown(() => Bloc.observer = observer);
    final paused = <NarrationState>[];
    final states = narrator.states
        .where((state) => state.status == NarrationStatus.paused)
        .listen(paused.add);
    addTearDown(states.cancel);

    for (final size in const [
      Size(466, 678),
      Size(951, 669),
      Size(669, 951),
      Size(1180, 820),
      Size(951, 669),
    ]) {
      tester.view.physicalSize = size;
      await tester.pump();
      final before = narrator.state.sentence;
      await reads(before + 2);
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull, reason: '$size');
      expect(tester.state(text), same(state), reason: '$size');
      final view = tester.getRect(text);
      final rect = bookTextRect(tester, 'Sentence ${narrator.state.sentence}.');
      expect(rect, isNotNull, reason: '$size');
      expect(view.contains(rect!.center), isTrue, reason: '$rect is not in $view at $size');
    }

    // Only the narrator speaks to the bloc.
    expect(
      events.sent.where((event) => !event.contains('narrated') && !event.contains('lengthHeard')),
      isEmpty,
    );
    expect(paused, isEmpty);
    expect(errors, isEmpty);
  });
}
