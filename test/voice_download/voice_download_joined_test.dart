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

const String _folder = 'voices/supertonic-3';
const String _a = '$_folder/a';
const String _b = '$_folder/b';
const String _c = '$_folder/c';

/// The bloc, the repository and the downloader as the app joins them. Only the package is a fake:
/// what counts is which files it has on their way, whatever the screen says.
void main() {
  late Directory support;
  late FakeBackgroundPackage package;
  late VoiceDownloadBloc bloc;

  /// Holds every hash until completed.
  Completer<void>? hashGate;
  late Completer<void> hashing;

  final contents = <String, List<int>>{
    _a: List<int>.filled(100, 1),
    _b: List<int>.filled(900, 2),
    _c: List<int>.filled(500, 3),
  };

  setUp(() {
    final transformer = Bloc.transformer;
    Bloc.transformer = sequential<Object?>();
    addTearDown(() => Bloc.transformer = transformer);
    support = Directory.systemTemp.createTempSync('voice_download_joined_test');
    package = FakeBackgroundPackage();
    hashGate = null;
    hashing = Completer<void>();
    bloc = VoiceDownloadBloc(
      repository: VoiceDownloadRepositoryImpl(
        downloader: BackgroundFileDownloader(
          supportDirectory: support.path,
          partialFolder: 'voices/partial',
          package: package,
        ),
        preferences: FakePreferences(),
        supportDirectory: support.path,
        baseUrl: 'https://voices.test',
        files: <VoiceFile>[
          for (final MapEntry(key: id, value: bytes) in contents.entries)
            VoiceFile(
              name: id.split('/').last,
              bytes: bytes.length,
              sha256: '${sha256.convert(bytes)}',
            ),
        ],
        hash: (path) async {
          if (!hashing.isCompleted) hashing.complete();
          await hashGate?.future;
          return '${sha256.convert(File(path).readAsBytesSync())}';
        },
      ),
    );
  });

  tearDown(() async {
    await bloc.close();
    support.deleteSync(recursive: true);
  });

  void place(String id, [List<int>? bytes]) => File('${support.path}/$id')
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes ?? contents[id]!);

  void arrive(String id, [List<int>? bytes]) {
    place(id, bytes);
    package.tell(bd.TaskStatus.complete, id: id);
  }

  Future<void> reach<T extends VoicesOnDevice>() async {
    if (bloc.state.data is! T) await bloc.stream.firstWhere((state) => state.data is T);
  }

  /// Starts, and waits until the package has all three files.
  Future<void> start() async {
    bloc.add(const VoiceDownloadEvent.start());
    await package.asked(3);
    await pumpEventQueue();
    expect(package.active, <String>{_a, _b, _c});
  }

  test('a pause right after the start holds every file until the resume', () async {
    bloc
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.pause());
    await reach<VoicesPaused>();
    await package.asked(3);
    await pumpEventQueue();
    expect(package.active, isEmpty);

    final calls = package.calls.length;
    bloc.add(const VoiceDownloadEvent.resume());
    await package.asked(calls + 3);
    await pumpEventQueue();
    expect(package.active, <String>{_a, _b, _c});
    expect(bloc.state.data, isA<VoicesDownloading>());
  });

  test('a pause while files are hashed at the start holds the others', () async {
    place(_a);
    hashGate = Completer<void>();
    bloc.add(const VoiceDownloadEvent.start());
    await hashing.future;
    bloc.add(const VoiceDownloadEvent.pause());
    await reach<VoicesPaused>();
    hashGate!.complete();
    await package.asked(2);
    await pumpEventQueue();

    expect(package.active, isEmpty);
    expect(bloc.state.data, isA<VoicesPaused>());
  });

  test('a pause while a damaged file is replaced holds the replacement', () async {
    await start();
    hashGate = Completer<void>();
    arrive(_a, List<int>.filled(100, 9));
    await hashing.future;
    bloc.add(const VoiceDownloadEvent.pause());
    await reach<VoicesPaused>();
    hashGate!.complete();
    // Two pauses, and what is asked for the replacement.
    await package.asked(6);
    await pumpEventQueue();
    expect(package.active, isEmpty);

    final calls = package.calls.length;
    bloc.add(const VoiceDownloadEvent.resume());
    await package.asked(calls + 3);
    await pumpEventQueue();
    contents.keys.forEach(arrive);
    await reach<VoicesReady>();
  });

  test('one file without space holds the others, and a new start keeps what is there', () async {
    await start();
    arrive(_a);
    await bloc.stream.firstWhere(
      (state) => switch (state.data) {
        VoicesDownloading(done: 100) => true,
        _ => false,
      },
    );
    package.tell(
      bd.TaskStatus.failed,
      id: _b,
      exception: bd.TaskFileSystemException('No space left on device'),
    );
    await reach<VoicesFailed>();
    await pumpEventQueue();
    expect(bloc.state.data, const VoicesOnDevice.failed(problem: VoiceDownloadProblem.noSpace));
    expect(package.active, isEmpty);

    package.calls.clear();
    bloc.add(const VoiceDownloadEvent.start());
    await package.asked(2);
    await pumpEventQueue();
    expect(package.calls, unorderedEquals(<String>['resume', 'enqueue']));
    expect(package.active, <String>{_b, _c});
    arrive(_b);
    arrive(_c);
    await reach<VoicesReady>();
  });

  test('a file that waits for its next try as another fails is held once it runs', () async {
    await start();
    package
      ..pauses = false
      ..tell(
        bd.TaskStatus.failed,
        id: _a,
        exception: bd.TaskFileSystemException('No space left on device'),
      );
    await reach<VoicesFailed>();
    await pumpEventQueue();
    expect(package.active, <String>{_b, _c});

    package
      ..pauses = true
      ..tell(bd.TaskStatus.running, id: _b)
      ..tell(bd.TaskStatus.enqueued, id: _c);
    await pumpEventQueue();
    expect(package.active, isEmpty);
  });

  test('a removal waits for what the package has not answered yet', () async {
    package.enqueueGate = Completer<void>();
    bloc.add(const VoiceDownloadEvent.start());
    await package.asked(3);
    final removed = bloc.stream.firstWhere((state) => state is VoiceDownload$SuccessfulState);
    bloc.add(const VoiceDownloadEvent.remove());
    await pumpEventQueue();
    package.enqueueGate!.complete();
    await removed;
    await pumpEventQueue();

    expect(bloc.state.data, const VoicesOnDevice.missing());
    expect(package.active, isEmpty);
    expect(Directory('${support.path}/voices').existsSync(), isFalse);
  });

  test('a start right after a removal fetches everything, not held by an earlier pause', () async {
    await start();
    bloc
      ..add(const VoiceDownloadEvent.pause())
      ..add(const VoiceDownloadEvent.remove())
      ..add(const VoiceDownloadEvent.start());
    await bloc.stream.firstWhere((state) => state is VoiceDownload$SuccessfulState);
    final calls = package.calls.length;
    await package.asked(calls + 3);
    await pumpEventQueue();
    expect(package.active, <String>{_a, _b, _c});
  });
}
