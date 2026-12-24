import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

/// Speaks with the real voices. They are not downloaded here: without them on the device the tests
/// that need them are skipped.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late String voices;
  late bool hasVoices;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('speech_maker_test');
    final support = await getApplicationSupportDirectory();
    voices = '${support.path}/voices/supertonic-3';
    hasVoices = voiceFiles.every((file) {
      final onDevice = File('$voices/${file.name}');
      return onDevice.existsSync() && onDevice.lengthSync() == file.bytes;
    });
  });
  tearDown(() => folder.deleteSync(recursive: true));

  SpeechMaker maker(String voices) => SpeechMaker(voices, temporaryDirectory: () async => folder);

  List<File> files() => folder.listSync(recursive: true).whereType<File>().toList();

  Matcher throwsProblem(SpeechProblem problem) =>
      throwsA(isA<SpeechException>().having((error) => error.problem, 'problem', problem));

  testWidgets('speaks English and Russian into sound files, and leaves nothing after close', (
    _,
  ) async {
    if (!hasVoices) {
      markTestSkipped('The voices are not on this device: download them in the app first');
      return;
    }
    final speech = maker(voices);

    for (final (text, language) in [
      ('The evening was quiet, and the lamps were lit.', 'en'),
      ('Вечер был тихим, и в доме зажгли лампы.', 'ru'),
      ('The language is worked out by the voices.', 'na'),
    ]) {
      final audio = await speech.speak(text, voice: 0, language: language);

      expect(audio.length, greaterThan(const Duration(milliseconds: 500)), reason: language);
      final bytes = File(audio.path).readAsBytesSync();
      final header = ByteData.sublistView(bytes, 0, 44);
      expect(String.fromCharCodes(bytes, 0, 4), 'RIFF');
      expect(String.fromCharCodes(bytes, 8, 16), 'WAVEfmt ');
      expect(header.getUint32(4, Endian.little), bytes.length - 8);
      expect(header.getUint16(20, Endian.little), 1); // PCM
      expect(header.getUint16(22, Endian.little), 1); // one channel
      expect(header.getUint16(34, Endian.little), 16);
      expect(header.getUint32(40, Endian.little), bytes.length - 44);
      final rate = header.getUint32(24, Endian.little);
      expect((bytes.length - 44) / 2 / rate, closeTo(audio.length.inMicroseconds / 1e6, 0.001));
      final samples = Int16List.sublistView(bytes, 44);
      expect(samples.any((sample) => sample.abs() > 1000), isTrue, reason: 'only silence');
    }
    expect(files(), hasLength(3));

    // A piece asked for just before is finished first.
    final last = speech.speak('One more.', voice: 1, language: 'en');
    await speech.close();
    expect((await last).length, greaterThan(Duration.zero));
    expect(files(), isEmpty);
    await expectLater(speech.speak('Late.', voice: 0, language: 'en'), throwsStateError);
  });

  testWidgets('a language the voices do not know is a failure, and the next sentence works', (
    _,
  ) async {
    if (!hasVoices) {
      markTestSkipped('The voices are not on this device: download them in the app first');
      return;
    }
    final speech = maker(voices);
    addTearDown(speech.close);

    await expectLater(
      speech.speak('Nobody speaks this.', voice: 0, language: 'xx'),
      throwsProblem(SpeechProblem.noSound),
    );
    final audio = await speech.speak('This works.', voice: 0, language: 'en');
    expect(audio.length, greaterThan(Duration.zero));
  });

  testWidgets('an empty folder of voices is a failure, not a crash', (_) async {
    final empty = Directory('${folder.path}/voices')..createSync();
    final speech = maker(empty.path);
    addTearDown(speech.close);

    await expectLater(
      speech.speak('Hello.', voice: 0, language: 'en'),
      throwsProblem(SpeechProblem.voices),
    );
  });

  testWidgets('voices cut short are a failure: the engine would end the app over them', (_) async {
    final cut = Directory('${folder.path}/voices')..createSync();
    for (final file in voiceFiles) {
      File('${cut.path}/${file.name}').writeAsBytesSync(Uint8List(100));
    }
    final speech = maker(cut.path);
    addTearDown(speech.close);

    await expectLater(
      speech.speak('Hello.', voice: 0, language: 'en'),
      throwsProblem(SpeechProblem.voices),
    );
  });

  testWidgets('files left from last time are deleted, those of others stay', (_) async {
    final left = File('${folder.path}/narration/old/0.wav')..createSync(recursive: true);
    final others = File('${folder.path}/other.wav')..createSync();

    await maker(folder.path).close();

    expect(left.existsSync(), isFalse);
    expect(others.existsSync(), isTrue);
  });
}
