import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui';

import 'package:anyaudiobook/narration/data/speech_maker.dart';
import 'package:flutter_test/flutter_test.dart';

const String _logName = 'speech maker test';

/// Tells the test what the isolate does.
void _tell(String what) => IsolateNameServer.lookupPortByName(_logName)?.send(what);

/// How many pieces this isolate has been asked for.
int _asked = 0;

/// Stands in for the engine. A few texts make it misbehave.
Duration _engine(SpeechRequest request) {
  switch (request) {
    case SpeakRequest(:final text):
      _tell('speak $text, ${++_asked} here');
      switch (text) {
        case 'slow':
          sleep(const Duration(milliseconds: 50));
        case 'too slow':
          sleep(const Duration(milliseconds: 500));
        case 'silent':
          throw const SpeechException(SpeechProblem.noSound);
        case 'stuck':
          while (true) {}
        case 'exit':
          Isolate.exit();
      }
      try {
        request.write(Uint8List.fromList(text.codeUnits));
      } on Object {
        _tell('not written');
        rethrow;
      }
      _tell('written');
      return const Duration(seconds: 1);
    case FreeRequest():
      _tell('free');
      return Duration.zero;
  }
}

Duration _engineNotFreed(SpeechRequest request) =>
    request is FreeRequest ? throw const FormatException('not freed') : _engine(request);

void main() {
  late Directory folder;
  late List<Object> errors;
  late List<String> log;

  /// Told each new line of [log].
  late void Function(String line) onLog;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('speech_maker_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    errors = <Object>[];
    log = <String>[];
    onLog = (_) {};
    final port = ReceivePort();
    addTearDown(port.close);
    port.cast<String>().listen((line) {
      log.add(line);
      onLog(line);
    });
    IsolateNameServer.registerPortWithName(port.sendPort, _logName);
    addTearDown(() => IsolateNameServer.removePortNameMapping(_logName));
  });

  SpeechMaker maker({
    Future<Directory> Function()? temporaryDirectory,
    Duration Function(SpeechRequest request) engine = _engine,
    Duration speakTimeout = const Duration(seconds: 20),
    Duration closingTimeout = const Duration(seconds: 20),
  }) => SpeechMaker(
    '/voices',
    temporaryDirectory: temporaryDirectory ?? () async => folder,
    engine: engine,
    speakTimeout: speakTimeout,
    closingTimeout: closingTimeout,
    onError: (error, _) => errors.add(error),
  );

  Future<SpokenAudio> speak(SpeechMaker speech, String text) =>
      speech.speak(text, voice: 0, language: 'en');

  List<File> files() => folder.listSync(recursive: true).whereType<File>().toList();

  Matcher throwsProblem(SpeechProblem problem) =>
      throwsA(isA<SpeechException>().having((error) => error.problem, 'problem', problem));

  test('speaks into files of its own, and close frees the engine and deletes them', () async {
    final speech = maker();
    final first = await speak(speech, 'one');
    final second = await speak(speech, 'two');

    expect(File(first.path).readAsStringSync(), 'one');
    expect(File(second.path).readAsStringSync(), 'two');

    await speech.close();
    expect(log, ['speak one, 1 here', 'written', 'speak two, 2 here', 'written', 'free']);
    expect(files(), isEmpty);
    expect(errors, isEmpty);
    await expectLater(speak(speech, 'late'), throwsStateError);
    await speech.close();
  });

  test('closed while its isolate starts: the engine is not loaded after it was freed', () async {
    final speech = maker();
    final piece = expectLater(speak(speech, 'one'), throwsStateError);
    await speech.close();

    await piece;
    expect(log, ['free']);
    expect(Directory('${folder.path}/narration').listSync(), isEmpty);
    expect(errors, isEmpty);
  });

  test('closed in the middle of a piece: it is finished first, then the engine freed', () async {
    final speech = maker();
    final begun = Completer<void>();
    onLog = (_) => begun.isCompleted ? null : begun.complete();
    final piece = speak(speech, 'slow');
    await begun.future;
    await speech.close();

    expect((await piece).length, const Duration(seconds: 1));
    expect(log, ['speak slow, 1 here', 'written', 'free']);
    expect(files(), isEmpty);
    expect(errors, isEmpty);
  });

  test(
    'a piece that never comes is a failure, and the next one has an isolate of its own',
    () async {
      final speech = maker(
        speakTimeout: const Duration(milliseconds: 300),
        closingTimeout: const Duration(milliseconds: 50),
      );
      await speak(speech, 'one');
      await expectLater(speak(speech, 'stuck'), throwsProblem(SpeechProblem.noAnswer));
      await speak(speech, 'three');

      expect(log.where((line) => line != 'written'), [
        'speak one, 1 here',
        'speak stuck, 2 here',
        'speak three, 1 here',
      ]);
      await speech.close();
      expect(files(), isEmpty);
    },
  );

  test('after a piece that took too long the next one waits until the engine is freed', () async {
    final speech = maker(speakTimeout: const Duration(milliseconds: 300));
    await expectLater(speak(speech, 'too slow'), throwsProblem(SpeechProblem.noAnswer));
    await speak(speech, 'two');

    expect(log.where((line) => !line.contains('written')), [
      'speak too slow, 1 here',
      'free',
      'speak two, 1 here',
    ]);
    await speech.close();
    expect(errors, isEmpty);
  });

  test('a piece that took too long leaves no file, before close and after it', () async {
    final speech = maker(
      speakTimeout: const Duration(milliseconds: 300),
      closingTimeout: const Duration(milliseconds: 20),
    );
    final late = Completer<void>();
    onLog = (_) =>
        log.where((line) => line.contains('written')).length == 2 ? late.complete() : null;
    await speak(speech, 'one');
    await expectLater(speak(speech, 'too slow'), throwsProblem(SpeechProblem.noAnswer));
    expect(files(), hasLength(1));

    await speech.close();
    expect(files(), isEmpty);
    await late.future; // the isolate is that far only now
    expect(files(), isEmpty);
    expect(Directory('${folder.path}/narration').listSync(), isEmpty);
  });

  test('a piece without sound leaves no file', () async {
    final speech = maker();
    await expectLater(speak(speech, 'silent'), throwsProblem(SpeechProblem.noSound));

    expect(files(), isEmpty);
    await speech.close();
  });

  test('close completes over an engine that is stuck, and does the rest', () async {
    final speech = maker(
      speakTimeout: const Duration(milliseconds: 500),
      closingTimeout: const Duration(milliseconds: 50),
    );
    await speak(speech, 'one');
    final begun = Completer<void>();
    onLog = (_) => begun.isCompleted ? null : begun.complete();
    final piece = expectLater(speak(speech, 'stuck'), throwsA(anything));
    await begun.future;
    await speech.close();

    expect(errors, [isA<TimeoutException>()]);
    expect(files(), isEmpty);
    await piece;
  });

  test('close tells of a step that failed, and does the rest', () async {
    final speech = maker(engine: _engineNotFreed);
    await speak(speech, 'one');
    await speech.close();

    expect(errors, [isA<FormatException>()]);
    expect(files(), isEmpty);
  });

  test('an isolate that is gone is replaced with the next piece', () async {
    final speech = maker();
    await expectLater(speak(speech, 'exit'), throwsStateError);
    await speak(speech, 'two');

    expect(log, ['speak exit, 1 here', 'speak two, 1 here', 'written']);
    await speech.close();
  });

  test('no room for a folder is a failure of that piece only', () async {
    var full = true;
    final speech = maker(
      temporaryDirectory: () async =>
          full ? throw const FileSystemException('full', 'secret', OSError('', 28)) : folder,
    );
    await expectLater(
      speak(speech, 'one'),
      throwsA(
        isA<SpeechException>()
            .having((error) => error.problem, 'problem', SpeechProblem.storage)
            .having((error) => error.osErrorCode, 'osErrorCode', 28),
      ),
    );

    full = false;
    expect(File((await speak(speech, 'two')).path).existsSync(), isTrue);
    await speech.close();
    expect(errors, isEmpty);
  });

  test('a folder that the system has deleted already is no failure', () async {
    final speech = maker();
    await speak(speech, 'one');
    for (final entry in folder.listSync()) {
      entry.deleteSync(recursive: true);
    }
    final two = await speak(speech, 'two'); // makes it again
    expect(File(two.path).existsSync(), isTrue);

    for (final entry in folder.listSync()) {
      entry.deleteSync(recursive: true);
    }
    await speech.close();

    expect(errors, isEmpty);
  });

  test(
    'two at once leave each other alone, and so does one that comes while another closes',
    () async {
      final first = maker();
      final one = await speak(first, 'one');
      final second = maker();
      final two = await speak(second, 'two');
      expect(File(one.path).existsSync(), isTrue);

      final closing = first.close();
      final third = maker();
      final three = await speak(third, 'three');
      await closing;

      expect(files().map((file) => file.path), unorderedEquals([two.path, three.path]));
      await (second.close(), third.close()).wait;
      expect(files(), isEmpty);
      expect(errors, isEmpty);
    },
  );

  test('what an earlier run of the app left is deleted, the files of others stay', () async {
    final left = File('${folder.path}/narration/old/0.wav')..createSync(recursive: true);
    final others = File('${folder.path}/other.wav')..createSync();

    await maker().close(); // before anything is spoken

    expect(left.existsSync(), isFalse);
    expect(others.existsSync(), isTrue);
    expect(errors, isEmpty);
  });
}
