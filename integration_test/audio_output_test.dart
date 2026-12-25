import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:anyaudiobook/narration/data/audio_output.dart';
import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';

/// Plays silent files on the real player: what is checked is its order and its events.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late AudioPlayer player;
  late AudioOutput output;
  late List<String> events;
  late List<Object> errors;
  var files = 0;

  setUp(() async {
    folder = Directory.systemTemp.createTempSync('audio_output_test');
    player = AudioPlayer();
    await player.setVolume(0);
    errors = <Object>[];
    output = AudioOutput(player: player, onError: (error, _) => errors.add(error));
    events = <String>[];
    output.started.listen((sentence) => events.add('$sentence'));
    output.ranDry.listen((_) => events.add('dry'));
    output.playing.listen((playing) => events.add(playing ? 'goes on' : 'held'));
  });
  tearDown(() async {
    await output.close();
    folder.deleteSync(recursive: true);
  });

  SpokenAudio silence([Duration length = const Duration(milliseconds: 300)]) {
    const rate = 44100;
    final dataBytes = length.inMilliseconds * rate ~/ 1000 * 2;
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
    final path = '${folder.path}/${files++}.wav';
    File(path).writeAsBytesSync(bytes);
    return SpokenAudio(path: path, length: length);
  }

  /// Waits until [events] are [expected], and a little longer for one too many.
  Future<void> expectEvents(List<String> expected) async {
    final watch = Stopwatch()..start();
    while (events.length < expected.length && watch.elapsed < const Duration(seconds: 8)) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(events, expected);
    expect(errors, isEmpty);
  }

  testWidgets('plays in order, tells a sentence in two pieces once, and the end', (_) async {
    unawaited(output.play());
    for (final sentence in [4, 4, 5, 6]) {
      unawaited(output.add(sentence, silence()));
    }

    await expectEvents(['4', '5', '6', 'dry']);
  });

  testWidgets('goes on when more comes after it ran dry', (_) async {
    unawaited(output.play());
    unawaited(output.add(0, silence()));
    await expectEvents(['0', 'dry']);

    unawaited(output.add(0, silence()));
    unawaited(output.add(1, silence()));
    await expectEvents(['0', 'dry', '1', 'dry']);
  });

  testWidgets('what comes just as it ends is neither lost nor said twice', (_) async {
    unawaited(output.play());
    for (var sentence = 0; sentence < 12; sentence++) {
      // From well before the end of the one that sounds to just after it.
      unawaited(output.add(sentence, silence(const Duration(milliseconds: 200))));
      await Future<void>.delayed(Duration(milliseconds: 170 + sentence * 8));
    }
    await Future<void>.delayed(const Duration(seconds: 2));

    expect(events.where((event) => event != 'dry'), [for (var i = 0; i < 12; i++) '$i']);
    expect(events.last, 'dry');
    expect(errors, isEmpty);
  });

  /// Adds a file in the very moment the one before it ends, once for each of [lengths] of that one:
  /// the player on macOS stood still for good after some of these. The moment is a few milliseconds
  /// wide, so each round comes closer to it: earlier when it was too late. On Android some were told
  /// as started and passed over: each must take its time.
  Future<void> addInTheMoment(Iterable<int> lengths) async {
    var offset = const Duration(milliseconds: 110);
    for (final (round, milliseconds) in lengths.indexed) {
      events.clear();
      unawaited(output.clear());
      unawaited(output.play());
      final length = Duration(milliseconds: milliseconds);
      unawaited(output.add(0, silence(length)));
      final next = silence(const Duration(milliseconds: 200));
      await output.started.first;
      await Future<void>.delayed(length + offset);
      final late = events.contains('dry');
      final sounding = Stopwatch();
      final started = output.started.listen((_) => sounding.start());
      final over = output.ranDry.first;
      unawaited(output.add(1, next));
      offset += Duration(milliseconds: late ? -1 : 1);

      await over.timeout(const Duration(seconds: 5), onTimeout: () => fail('Stands in $round'));
      unawaited(started.cancel());
      expect(events.where((event) => event != 'dry'), ['0', '1']);
      expect(sounding.elapsedMilliseconds, greaterThan(150), reason: 'Passed over in $round');
    }
    expect(errors, isEmpty);
  }

  testWidgets('what comes in the very moment it ends is played, every time', (_) async {
    await addInTheMoment(Iterable<int>.generate(30, (_) => 200));
  });

  testWidgets('also after a file long enough to be asked about', (_) async {
    await addInTheMoment(Iterable<int>.generate(12, (round) => const [1000, 1200, 2000][round % 3]));
  });

  testWidgets('nothing sounds while paused, nor before play', (_) async {
    unawaited(output.add(0, silence(const Duration(seconds: 1))));
    unawaited(output.add(1, silence()));
    await expectEvents([]);

    unawaited(output.play());
    await expectEvents(['0']);
    unawaited(output.pause());
    final position = player.position;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(player.position - position, lessThan(const Duration(milliseconds: 100)));
    expect(events, ['0']);

    unawaited(output.play());
    await expectEvents(['0', '1', 'dry']);
  });

  testWidgets('cleared: silent at once, and nothing old is heard again', (_) async {
    unawaited(output.play());
    for (var sentence = 0; sentence < 3; sentence++) {
      unawaited(output.add(sentence, silence(const Duration(seconds: 1))));
    }
    await expectEvents(['0']);

    unawaited(output.clear());
    expect(player.playing, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(events, ['0']);

    unawaited(output.add(9, silence()));
    await expectEvents(['0', '9', 'dry']);
  });

  testWidgets('ten jumps in a row: only the last target is heard', (_) async {
    unawaited(output.play());
    unawaited(output.add(0, silence(const Duration(seconds: 1))));
    await expectEvents(['0']);

    for (var target = 10; target <= 100; target += 10) {
      unawaited(output.clear());
      unawaited(output.add(target, silence()));
      unawaited(output.add(target + 1, silence()));
    }
    await expectEvents(['0', '100', '101', 'dry']);
  });

  testWidgets('drops what follows the sentence that sounds, not its second piece', (_) async {
    unawaited(output.play());
    for (final sentence in [0, 1, 1, 2, 3]) {
      unawaited(output.add(sentence, silence(const Duration(milliseconds: 600))));
    }
    await expectEvents(['0', '1']);

    await output.dropAfterCurrent();
    await expectEvents(['0', '1', 'dry']);
  });

  testWidgets('what was heard leaves the player, and the order stays', (_) async {
    unawaited(output.play());
    var longest = 0;
    for (var sentence = 0; sentence < 60; sentence++) {
      await output.add(sentence, silence(const Duration(milliseconds: 100)));
      if (player.audioSources.length > longest) longest = player.audioSources.length;
      // A few stay ahead, as with the narrator.
      while (sentence - int.parse(events.lastOrNull ?? '0') > 3) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    await expectEvents([for (var i = 0; i < 60; i++) '$i', 'dry']);
    expect(longest, lessThan(10));
  });

  testWidgets('a pause that nobody here asked for is told, and its end', (_) async {
    unawaited(output.play());
    unawaited(output.add(0, silence(const Duration(milliseconds: 600))));
    await expectEvents(['0']);

    await player.pause(); // as just_audio does for a call
    await expectEvents(['0', 'held']);
    unawaited(player.play());
    await expectEvents(['0', 'held', 'goes on', 'dry']);
  });

  testWidgets('after a pause during the call its end does not go on', (_) async {
    unawaited(output.play());
    unawaited(output.add(0, silence(const Duration(milliseconds: 600))));
    await expectEvents(['0']);

    await player.pause();
    await output.pause();
    unawaited(player.play());
    await expectEvents(['0', 'held']);
    expect(player.playing, isFalse);
  });

  testWidgets('what is added during a call waits for its end', (_) async {
    unawaited(output.play());
    unawaited(output.add(0, silence(const Duration(milliseconds: 600))));
    await expectEvents(['0']);
    await player.pause();

    unawaited(output.clear());
    unawaited(output.add(5, silence()));
    await expectEvents(['0', 'held']);
    unawaited(player.play());
    await expectEvents(['0', 'held', 'goes on', '5', 'dry']);
  });

  testWidgets('a file that is gone: told by add, or skipped when it was ahead', (_) async {
    unawaited(output.play());
    const gone = SpokenAudio(path: '/nowhere/0.wav', length: Duration.zero);
    await expectLater(
      output.add(0, gone),
      throwsA(isA<SpeechException>().having((e) => '$e', 'text', isNot(contains('nowhere')))),
    );
    expect(events, ['dry']);
    events.clear();

    unawaited(output.clear());
    // Not shorter: Android does not start a file under half a second when the next one is missing.
    unawaited(output.add(1, silence(const Duration(seconds: 1))));
    unawaited(output.add(2, gone));
    unawaited(output.add(3, silence()));
    // The player on Android tries again for about 3 seconds before it gives up.
    await output.ranDry.first.timeout(const Duration(seconds: 15));
    expect(events, ['1', '3', 'dry']);
    expect(errors, everyElement(isA<SpeechException>()));
  });

  testWidgets('twice the speed takes half the time', (_) async {
    unawaited(output.setSpeed(2));
    unawaited(output.play());
    unawaited(output.add(0, silence(const Duration(seconds: 2))));
    await expectEvents(['0']);
    final watch = Stopwatch()..start();
    await expectEvents(['0', 'dry']);

    expect(watch.elapsed, lessThan(const Duration(milliseconds: 1500)));
  });
}
