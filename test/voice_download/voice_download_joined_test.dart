import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/data/background_file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_background_package.dart';
import '../helpers/fake_preferences.dart';

/// The bloc, the repository and the downloader as the app joins them. Only the package is a fake:
/// what counts is what it has on its way, whatever the screen says.
void main() {
  late Directory support;
  late FakeBackgroundPackage package;
  late FakePreferences preferences;
  late VoiceDownloadBloc bloc;

  /// Whether the device has room.
  late bool room;

  /// Holds every hash until completed.
  Completer<void>? hashGate;
  late Completer<void> hashing;

  /// In pieces of 200 bytes: one, five and three.
  final contents = <String, List<int>>{
    'a': List<int>.filled(100, 1),
    'b': List<int>.generate(900, (index) => index % 251),
    'c': List<int>.generate(500, (index) => index % 241),
  };
  const pieces = 9;

  /// The app as it starts: everything new but the disk, the preferences and the package.
  VoiceDownloadBloc open() => VoiceDownloadBloc(
    repository: VoiceDownloadRepositoryImpl(
      downloader: BackgroundFileDownloader(
        supportDirectory: support.path,
        folder: voicesRoot,
        pieceBytes: 200,
        package: package,
        freeSpace: (_) => room ? 1000000000 : 0,
      ),
      preferences: preferences,
      supportDirectory: support.path,
      baseUrl: 'https://voices.test',
      files: <VoiceFile>[
        for (final MapEntry(key: name, value: bytes) in contents.entries)
          VoiceFile(name: name, bytes: bytes.length, sha256: '${sha256.convert(bytes)}'),
      ],
      hash: (path) async {
        if (!hashing.isCompleted) hashing.complete();
        await hashGate?.future;
        return '${sha256.convert(File(path).readAsBytesSync())}';
      },
    ),
  );

  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    support = Directory.systemTemp.createTempSync('voice_download_joined_test');
    package = FakeBackgroundPackage(support.path);
    preferences = FakePreferences();
    room = true;
    hashGate = null;
    hashing = Completer<void>();
    bloc = open();
  });

  tearDown(() async {
    await bloc.close();
    support.deleteSync(recursive: true);
  });

  void place(String name) => File('${support.path}/voices/supertonic-3/$name')
    ..createSync(recursive: true)
    ..writeAsBytesSync(contents[name]!);

  /// The pieces of the file [name] arrive that are on their way.
  void arrive(String name, {List<int>? content}) {
    for (final task in package.running.toList()) {
      if (task.filename.startsWith('$name.')) package.arrive(task, content ?? contents[name]!);
    }
  }

  Future<void> reach(bool Function(VoicesOnDevice data) isThere) async {
    if (!isThere(bloc.state.data)) await bloc.stream.firstWhere((state) => isThere(state.data));
  }

  Future<void> reachDone(int done) =>
      reach((data) => data is VoicesDownloading && data.done == done);

  Future<void> start() async {
    bloc.add(const VoiceDownloadEvent.start());
    await package.has(pieces);
  }

  Future<void> finish() async {
    contents.keys.forEach(arrive);
    await reach((data) => data is VoicesReady);
    for (final MapEntry(key: name, value: bytes) in contents.entries) {
      expect(File('${support.path}/voices/supertonic-3/$name').readAsBytesSync(), bytes);
    }
  }

  test('every piece of every file is asked for at once, and the voices arrive', () async {
    await start();
    await finish();
  });

  test('a pause right after the start leaves nothing on its way', () async {
    bloc
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.pause());
    await reach((data) => data is VoicesPaused);
    await pumpEventQueue();
    expect(package.running, isEmpty);

    await start();
    await finish();
  });

  test('a pause while files are hashed at the start leaves nothing on its way', () async {
    place('a');
    hashGate = Completer<void>();
    bloc.add(const VoiceDownloadEvent.start());
    await hashing.future;
    bloc.add(const VoiceDownloadEvent.pause());
    await reach((data) => data is VoicesPaused);
    hashGate!.complete();
    await pumpEventQueue();
    expect(package.running, isEmpty);
    expect(bloc.state.data, isA<VoicesPaused>());
  });

  test('after a pause only what is missing is asked for', () async {
    await start();
    package
      ..arrive(package.task('b.0'), contents['b']!)
      ..arrive(package.task('b.3'), contents['b']!);
    await reachDone(400);
    bloc.add(const VoiceDownloadEvent.pause());
    await package.has(0);

    bloc.add(const VoiceDownloadEvent.start());
    await package.has(pieces - 2);
    expect(package.names, isNot(anyOf(contains('b.0'), contains('b.3'))));
    await finish();
  });

  // F1, F2, S1: the package is left with records of tasks nobody works on.
  test('after a kill the download goes on by itself with what is missing', () async {
    await start();
    package.arrive(package.task('c.1'), contents['c']!);
    await reachDone(200);
    final left = package.running.toList();
    await bloc.close();

    bloc = open()..add(const VoiceDownloadEvent.check());
    await package.has(0);
    await package.has(pieces - 1);
    expect(package.names, isNot(contains('c.1')));
    expect(package.running.toSet().intersection(left.toSet()), isEmpty);
    expect(bloc.state.data, isA<VoicesDownloading>());
    await finish();
  });

  test('after a long outage a new try keeps what is here', () async {
    await start();
    arrive('a');
    package.arrive(package.task('b.2'), contents['b']!);
    await reachDone(300);
    package.tell(
      package.task('b.1'),
      bd.TaskStatus.failed,
      exception: bd.TaskConnectionException('refused'),
    );
    await reach((data) => data is VoicesFailed);
    expect(
      bloc.state.data,
      const VoicesOnDevice.failed(problem: VoiceDownloadProblem.noConnection),
    );
    await package.has(0);

    bloc.add(const VoiceDownloadEvent.start());
    await package.has(pieces - 2);
    await finish();
  });

  // F2 and F5: Android calls it a broken connection, and may never get to its next try.
  for (final status in <bd.TaskStatus>[bd.TaskStatus.waitingToRetry, bd.TaskStatus.failed]) {
    test('a storage that fills up, told as ${status.name}, is said, and it goes on', () async {
      await start();
      package.arrive(package.task('b.2'), contents['b']!);
      await reachDone(200);
      room = false;
      package.tell(package.task('b.1'), status);
      await reach((data) => data is VoicesFailed);
      expect(bloc.state.data, const VoicesOnDevice.failed(problem: VoiceDownloadProblem.noSpace));
      await package.has(0);

      // Still full: the package cannot even keep its records.
      package.failure = Exception('database or disk is full');
      bloc.add(const VoiceDownloadEvent.start());
      await reach((data) => data is VoicesDownloading);
      await reach((data) => data is VoicesFailed);
      expect(bloc.state.data, const VoicesOnDevice.failed(problem: VoiceDownloadProblem.noSpace));

      package.failure = null;
      room = true;
      bloc.add(const VoiceDownloadEvent.start());
      await package.has(pieces - 1);
      await finish();
    });
  }

  test('a damaged file costs that file only', () async {
    await start();
    arrive('b');
    await reachDone(900);
    arrive('a', content: List<int>.filled(100, 9));
    await package.has(4);
    expect(package.names, <String>{'a.0', 'c.0', 'c.1', 'c.2'});
    await finish();
  });

  test('a pause while a damaged file is found leaves nothing on its way', () async {
    await start();
    hashGate = Completer<void>();
    arrive('a', content: List<int>.filled(100, 9));
    await hashing.future;
    bloc.add(const VoiceDownloadEvent.pause());
    await reach((data) => data is VoicesPaused);
    hashGate!.complete();
    await package.has(0);
    await pumpEventQueue();
    expect(package.running, isEmpty);

    await start();
    await finish();
  });

  test('a removal waits for what the package has not answered yet', () async {
    package.gate = Completer<void>();
    bloc.add(const VoiceDownloadEvent.start());
    await package.given;
    final removed = bloc.stream.firstWhere((state) => state is VoiceDownload$SuccessfulState);
    bloc.add(const VoiceDownloadEvent.remove());
    await pumpEventQueue();
    package.gate!.complete();
    await removed;

    expect(bloc.state.data, const VoicesOnDevice.missing());
    expect(package.running, isEmpty);
    expect(Directory('${support.path}/voices').existsSync(), isFalse);
  });

  test('a start right after a pause and a removal fetches everything', () async {
    await start();
    bloc
      ..add(const VoiceDownloadEvent.pause())
      ..add(const VoiceDownloadEvent.remove())
      ..add(const VoiceDownloadEvent.start());
    await package.has(0);
    await package.has(pieces);
    await finish();
  });
}
