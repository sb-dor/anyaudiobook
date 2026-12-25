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
          // An isolate in the middle of a piece takes no message: the sign is a folder.
          while (!_sign(request.voices).existsSync()) {
            sleep(const Duration(milliseconds: 1));
          }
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

/// Lets 'slow' go on, once it is there.
Directory _sign(String voices) => Directory('$voices/go on');

Duration _engineNotFreed(SpeechRequest request) =>
    request is FreeRequest ? throw const FormatException('not freed') : _engine(request);

const Duration _speakLimit = Duration(minutes: 1);
const Duration _closingLimit = Duration(seconds: 30);

/// The time limits of what runs in it. They are over when the test says so, never by themselves: how
/// busy the machine is makes no difference.
class _Limits {
  final List<_Limit> _running = <_Limit>[];
  Completer<void> _added = Completer<void>();

  Future<void> run(Future<void> Function() body) => runZoned(
    body,
    zoneSpecification: ZoneSpecification(
      createTimer: (_, _, _, duration, onOver) {
        final limit = _Limit(duration, onOver);
        _running.add(limit);
        _added.complete();
        _added = Completer<void>();
        return limit;
      },
    ),
  );

  /// The oldest limit of this [length] that still runs is over; waits for one if there is none.
  Future<void> pass(Duration length) async {
    while (true) {
      _running.removeWhere((limit) => !limit.isActive);
      for (final limit in _running) {
        if (limit.length == length) return limit.pass();
      }
      await _added.future;
    }
  }
}

class _Limit implements Timer {
  _Limit(this.length, this._onOver);

  final Duration length;
  final void Function() _onOver;

  @override
  bool isActive = true;

  @override
  int get tick => isActive ? 0 : 1;

  @override
  void cancel() => isActive = false;

  void pass() {
    isActive = false;
    _onOver();
  }
}

void main() {
  late Directory folder;
  late List<Object> errors;
  late List<String> log;
  late StreamController<void> logged;
  late _Limits limits;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('speech_maker_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    errors = <Object>[];
    log = <String>[];
    logged = StreamController<void>.broadcast(sync: true);
    addTearDown(() => logged.close());
    limits = _Limits();
    final port = ReceivePort();
    addTearDown(port.close);
    port.cast<String>().listen((line) {
      log.add(line);
      logged.add(null);
    });
    IsolateNameServer.registerPortWithName(port.sendPort, _logName);
    addTearDown(() => IsolateNameServer.removePortNameMapping(_logName));
  });

  SpeechMaker maker({
    Future<Directory> Function()? temporaryDirectory,
    Duration Function(SpeechRequest request) engine = _engine,
  }) => SpeechMaker(
    folder.path,
    temporaryDirectory: temporaryDirectory ?? () async => folder,
    engine: engine,
    speakTimeout: _speakLimit,
    closingTimeout: _closingLimit,
    onError: (error, _) => errors.add(error),
  );

  /// A test in which no time limit is over before it says so.
  void speaking(String description, Future<void> Function() body) =>
      test(description, () => limits.run(body));

  /// Waits until the isolates have told [line].
  Future<void> told(String line) async {
    while (!log.contains(line)) {
      await logged.stream.first;
    }
  }

  void letSlowGoOn() => _sign(folder.path).createSync();

  Future<SpokenAudio> speak(SpeechMaker speech, String text) =>
      speech.speak(text, voice: 0, language: 'en');

  List<File> files() => folder.listSync(recursive: true).whereType<File>().toList();

  Matcher throwsProblem(SpeechProblem problem) =>
      throwsA(isA<SpeechException>().having((error) => error.problem, 'problem', problem));

  speaking('speaks into files of its own, and close frees the engine and deletes them', () async {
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

  speaking(
    'closed while its isolate starts: the engine is not loaded after it was freed',
    () async {
      final speech = maker();
      final piece = expectLater(speak(speech, 'one'), throwsStateError);
      await speech.close();

      await piece;
      expect(log, ['free']);
      expect(Directory('${folder.path}/narration').listSync(), isEmpty);
      expect(errors, isEmpty);
    },
  );

  speaking(
    'closed in the middle of a piece: it is finished first, then the engine freed',
    () async {
      final speech = maker();
      final piece = speak(speech, 'slow');
      await told('speak slow, 1 here');
      final closing = speech.close();
      letSlowGoOn();
      await closing;

      expect((await piece).length, const Duration(seconds: 1));
      expect(log, ['speak slow, 1 here', 'written', 'free']);
      expect(files(), isEmpty);
      expect(errors, isEmpty);
    },
  );

  speaking(
    'a piece that never comes is a failure, and the next one has an isolate of its own',
    () async {
      final speech = maker();
      await speak(speech, 'one');
      final stuck = expectLater(speak(speech, 'stuck'), throwsProblem(SpeechProblem.noAnswer));
      await told('speak stuck, 2 here');
      await limits.pass(_speakLimit);
      await stuck;
      final three = speak(speech, 'three');
      await limits.pass(_closingLimit); // it is waited for no longer
      await three;
      await limits.pass(_speakLimit); // and now it is killed

      expect(log.where((line) => line != 'written'), [
        'speak one, 1 here',
        'speak stuck, 2 here',
        'speak three, 1 here',
      ]);
      await speech.close();
      expect(files(), isEmpty);
    },
  );

  speaking(
    'after a piece that took too long the next one waits until the engine is freed',
    () async {
      final speech = maker();
      final slow = expectLater(speak(speech, 'slow'), throwsProblem(SpeechProblem.noAnswer));
      await told('speak slow, 1 here');
      await limits.pass(_speakLimit);
      await slow;
      final two = speak(speech, 'two');
      // Asked for later, in an isolate that is yet to start: a 'two' that did not wait came before it.
      final other = maker();
      await speak(other, 'other');
      letSlowGoOn();
      await two;

      expect(log.where((line) => !line.contains('written')), [
        'speak slow, 1 here',
        'speak other, 1 here',
        'free',
        'speak two, 1 here',
      ]);
      await other.close();
      await speech.close();
      expect(errors, isEmpty);
    },
  );

  speaking('a piece that took too long leaves no file, before close and after it', () async {
    final speech = maker();
    await speak(speech, 'one');
    final slow = expectLater(speak(speech, 'slow'), throwsProblem(SpeechProblem.noAnswer));
    await told('speak slow, 2 here');
    await limits.pass(_speakLimit);
    await slow;
    expect(files(), hasLength(1));

    final closing = speech.close();
    await limits.pass(_closingLimit);
    await closing;
    expect(files(), isEmpty);
    letSlowGoOn();
    await told('free'); // after it tried to write
    expect(log, contains('not written'));
    expect(files(), isEmpty);
    expect(Directory('${folder.path}/narration').listSync(), isEmpty);
  });

  speaking('a piece without sound leaves no file', () async {
    final speech = maker();
    await expectLater(speak(speech, 'silent'), throwsProblem(SpeechProblem.noSound));

    expect(files(), isEmpty);
    await speech.close();
  });

  speaking('close completes over an engine that is stuck, and does the rest', () async {
    final speech = maker();
    await speak(speech, 'one');
    final piece = expectLater(speak(speech, 'stuck'), throwsProblem(SpeechProblem.noAnswer));
    await told('speak stuck, 2 here');
    final closing = speech.close();
    await limits.pass(_closingLimit);
    await closing;

    expect(errors, [isA<TimeoutException>()]);
    expect(files(), isEmpty);
    await limits.pass(_speakLimit);
    await piece;
    await limits.pass(_speakLimit); // the isolate is killed
  });

  speaking('close tells of a step that failed, and does the rest', () async {
    final speech = maker(engine: _engineNotFreed);
    await speak(speech, 'one');
    await speech.close();

    expect(errors, [isA<FormatException>()]);
    expect(files(), isEmpty);
  });

  speaking('an isolate that is gone is replaced with the next piece', () async {
    final speech = maker();
    await expectLater(speak(speech, 'exit'), throwsStateError);
    await speak(speech, 'two');

    expect(log, ['speak exit, 1 here', 'speak two, 1 here', 'written']);
    await speech.close();
  });

  speaking('no room for a folder is a failure of that piece only', () async {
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

  speaking('a folder that the system has deleted already is no failure', () async {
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

  speaking(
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

  speaking('what an earlier run of the app left is deleted, the files of others stay', () async {
    final left = File('${folder.path}/narration/old/0.wav')..createSync(recursive: true);
    final others = File('${folder.path}/other.wav')..createSync();

    await maker().close(); // before anything is spoken

    expect(left.existsSync(), isFalse);
    expect(others.existsSync(), isTrue);
    expect(errors, isEmpty);
  });
}
