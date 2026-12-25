import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_file_downloader.dart';
import '../helpers/fake_preferences.dart';

final List<int> _small = List<int>.filled(100, 1);
final List<int> _large = List<int>.generate(900, (index) => index % 251);

VoiceFile _file(String name, List<int> bytes) =>
    VoiceFile(name: name, bytes: bytes.length, sha256: '${sha256.convert(bytes)}');

/// What a download told, from its first number to its end.
final class _Run {
  _Run(Stream<int> stream) {
    subscription = stream.listen(
      (count) {
        done.add(count);
        _waiting.remove(count)?.complete();
      },
      onError: (Object error) => this.error = error,
      onDone: ended.complete,
    );
  }

  final Map<int, Completer<void>> _waiting = <int, Completer<void>>{};

  /// Waits until the count is [count].
  Future<void> at(int count) => done.lastOrNull == count
      ? Future<void>.value()
      : _waiting.putIfAbsent(count, Completer<void>.new).future;

  // Cancelled by the tests that leave a download.
  // ignore: cancel_subscriptions
  late final StreamSubscription<int> subscription;
  final List<int> done = <int>[];
  final Completer<void> ended = Completer<void>();
  Object? error;
}

void main() {
  late Directory support;
  late FakeFileDownloader downloader;
  late FakePreferences preferences;

  final files = <VoiceFile>[_file('small.bin', _small), _file('large.onnx', _large)];

  /// The hash of the app, on its own isolate, unless a test gives another.
  late Future<String> Function(String path) hash;

  VoiceDownloadRepositoryImpl repository() => VoiceDownloadRepositoryImpl(
    downloader: downloader,
    preferences: preferences,
    supportDirectory: support.path,
    baseUrl: 'https://voices.test/pinned',
    files: files,
    hash: hash,
  );

  File stored(String name) => File('${support.path}/voices/supertonic-3/$name');

  void place(String name, List<int> bytes) => stored(name)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);

  setUp(() {
    support = Directory.systemTemp.createTempSync('voice_download_test');
    downloader = FakeFileDownloader(support.path);
    preferences = FakePreferences();
    hash = hashOfFile;
  });

  tearDown(() => support.deleteSync(recursive: true));

  test('the progress adds up over the files', () async {
    final run = _Run(repository().download());
    await downloader.asked(2);
    // Both are fetched at once: either may be asked for first.
    expect(
      downloader.addresses,
      unorderedEquals(<Uri>[
        Uri.parse('https://voices.test/pinned/small.bin'),
        Uri.parse('https://voices.test/pinned/large.onnx'),
      ]),
    );

    downloader.progress('large.onnx', 450);
    await run.at(450);
    downloader.progress('small.bin', 50);
    await run.at(500);
    downloader.finish('small.bin', _small);
    await run.at(550);
    downloader.finish('large.onnx', _large);
    await run.ended.future;

    expect(run.done.last, 1000);
    expect(run.error, isNull);
    expect(await repository().readyDirectory(), '${support.path}/voices/supertonic-3');
    expect(await repository().unfinished(), isNull);
  });

  test('a file already checked is not fetched again after a restart', () async {
    final first = _Run(repository().download());
    await downloader.asked(2);
    downloader.finish('small.bin', _small);
    await first.at(100);
    await first.subscription.cancel();

    downloader = FakeFileDownloader(support.path);
    final second = _Run(repository().download());
    await downloader.asked(1);

    expect(downloader.requested, <String>['large.onnx']);
    expect(second.done.first, 100);
    downloader.finish('large.onnx', _large);
    await second.ended.future;
    expect(second.done.last, 1000);
  });

  test('a file that arrived while the app was closed is checked, not fetched', () async {
    place('small.bin', _small);
    place('large.onnx', _large);

    final run = _Run(repository().download());
    await run.ended.future;

    expect(downloader.requested, isEmpty);
    expect(run.done.last, 1000);
  });

  test('a file the system finishes while others are hashed is kept', () async {
    final (hashing, gate) = (Completer<void>(), Completer<void>());
    hash = (path) async {
      if (!hashing.isCompleted) hashing.complete();
      await gate.future;
      return hashOfFile(path);
    };
    place('large.onnx', _large);

    final run = _Run(repository().download());
    // The small one was missing when its turn came.
    await hashing.future;
    place('small.bin', _small);
    gate.complete();
    await Future.any(<Future<void>>[run.ended.future, downloader.asked(1)]);

    expect(downloader.requested, isEmpty);
    expect(stored('small.bin').existsSync(), isTrue);
    await run.ended.future;
    expect(run.done.last, 1000);
  });

  test('a wrong file is fetched once more', () async {
    place('small.bin', _small);
    final run = _Run(repository().download());
    await downloader.asked(1);
    downloader.finish('large.onnx', List<int>.filled(_large.length, 7));
    await downloader.asked(2);
    expect(downloader.requested, <String>['large.onnx', 'large.onnx']);
    expect(stored('large.onnx').existsSync(), isFalse);

    downloader.finish('large.onnx', _large);
    await run.ended.future;
    expect(run.error, isNull);
    expect(run.done.last, 1000);
  });

  test('a file that is wrong twice is a damaged download', () async {
    place('small.bin', _small);
    final run = _Run(repository().download());
    await downloader.asked(1);
    downloader.finish('large.onnx', List<int>.filled(_large.length, 7));
    await downloader.asked(2);
    // Too short this time: the size alone tells.
    downloader.finish('large.onnx', <int>[1, 2, 3]);
    await run.ended.future;

    expect(
      run.error,
      isA<VoiceDownloadException>().having(
        (error) => error.problem,
        'problem',
        VoiceDownloadProblem.damaged,
      ),
    );
    expect(stored('large.onnx').existsSync(), isFalse);
    expect(await repository().readyDirectory(), isNull);
    expect(await repository().unfinished(), isNull, reason: 'a restart would fetch it for nothing');
  });

  test('a full storage is told, and a new start skips what is there', () async {
    final first = _Run(repository().download());
    await downloader.asked(2);
    downloader.finish('small.bin', _small);
    await first.at(100);
    downloader.fail('large.onnx', const FileDownloadNoSpaceException());
    await first.ended.future;

    expect(
      first.error,
      isA<VoiceDownloadException>().having(
        (error) => error.problem,
        'problem',
        VoiceDownloadProblem.noSpace,
      ),
    );
    expect(downloader.stops, 1, reason: 'the rest waits for the new start');

    final second = _Run(repository().download());
    await downloader.asked(3);
    expect(downloader.requested.last, 'large.onnx');
    downloader.finish('large.onnx', _large);
    await second.ended.future;
    expect(second.error, isNull);
  });

  test('a lost connection is told as such, a refusal of the server as it is', () async {
    final lost = _Run(repository().download());
    await downloader.asked(2);
    downloader.fail('small.bin', const FileDownloadConnectionException());
    await lost.ended.future;
    expect(
      lost.error,
      isA<VoiceDownloadException>().having(
        (error) => error.problem,
        'problem',
        VoiceDownloadProblem.noConnection,
      ),
    );

    final refused = _Run(repository().download());
    await downloader.asked(4);
    downloader.fail('small.bin', const FileDownloadRefusedException(500));
    await refused.ended.future;
    expect(refused.error, isA<FileDownloadRefusedException>());
  });

  test('a pause keeps the count, though what was on its way is fetched again', () async {
    final first = _Run(repository().download());
    await downloader.asked(2);
    downloader
      ..progress('large.onnx', 450)
      ..progress('small.bin', 0);
    await first.at(450);

    await first.subscription.cancel();
    await repository().pause();
    expect(downloader.stops, 1);
    expect(
      await repository().unfinished(),
      isA<UnfinishedDownload>().having((it) => it.paused, 'paused', isTrue),
    );

    final second = _Run(repository().download());
    await downloader.asked(4);
    expect(
      await repository().unfinished(),
      isA<UnfinishedDownload>().having((it) => it.paused, 'paused', isFalse),
    );
    downloader
      ..progress('small.bin', 0)
      ..progress('large.onnx', 400);
    await pumpEventQueue();
    downloader.progress('large.onnx', 540);
    await second.at(540);
    expect(second.done.first, 450);
    expect(second.done, orderedEquals(<int>[...second.done]..sort()));
    await second.subscription.cancel();
  });

  test('the downloader is told when the app leaves and when it is back', () {
    repository().handOver();
    expect((downloader.handovers, downloader.looks), (1, 0));
    repository().lookAgain();
    expect((downloader.handovers, downloader.looks), (1, 1));
  });

  test('a pause that fails tells no path', () async {
    downloader.stopFailure = PathAccessException(
      '${support.path}/voices',
      const OSError('Permission denied', 13),
    );
    await expectLater(
      repository().pause(),
      throwsA(isNot(predicate<Object>((error) => '$error'.contains(support.path)))),
    );
  });

  test('a count whose files are gone starts from what is there', () async {
    // What the first version of the download had of a file is not a piece of it.
    const large = VoiceFile(name: 'large.onnx', bytes: 78000000, sha256: '');
    preferences = FakePreferences(<String, Object>{
      'voices.download': 'running',
      'voices.done': 60000000,
    });
    final run = _Run(
      VoiceDownloadRepositoryImpl(
        downloader: downloader,
        preferences: preferences,
        supportDirectory: support.path,
        baseUrl: 'https://voices.test/pinned',
        files: const <VoiceFile>[large],
      ).download(),
    );
    await downloader.asked(1);
    downloader.progress('large.onnx', 0);
    await run.at(0);
    expect(run.done, <int>[60000000, 0]);
    await run.subscription.cancel();
  });

  test('after a restart the count goes on from the last one', () async {
    final first = _Run(repository().download());
    await downloader.asked(2);
    downloader.progress('large.onnx', 450);
    await first.at(450);
    await repository().pause();
    await first.subscription.cancel();

    expect((await repository().unfinished())?.done, 450);
    downloader = FakeFileDownloader(support.path);
    final second = _Run(repository().download());
    await downloader.asked(2);
    expect(second.done, <int>[450]);
    // One of the two has not said yet how far it is.
    downloader.progress('small.bin', 10);
    await pumpEventQueue();
    expect(second.done.last, 450);
    downloader.progress('large.onnx', 450);
    await second.at(460);
    await second.subscription.cancel();
  });

  test('removing deletes the folder and stops the download', () async {
    place('small.bin', _small);
    place('large.onnx', _large);
    File('${support.path}/voices/pieces/large.onnx.0')
      ..createSync(recursive: true)
      ..writeAsBytesSync(_small);
    expect(await repository().readyDirectory(), isNotNull);

    await repository().remove();

    expect(downloader.stops, 1);
    expect(Directory('${support.path}/voices').existsSync(), isFalse);
    expect(await repository().readyDirectory(), isNull);
    expect(await repository().unfinished(), isNull);
    expect(preferences.values, isEmpty);
    // Nothing to remove is no failure.
    await repository().remove();
  });

  test('a partial file never counts as ready', () async {
    place('small.bin', _small);
    place('large.onnx', _large.sublist(0, 500));
    expect(await repository().readyDirectory(), isNull);

    final run = _Run(repository().download());
    await downloader.asked(1);
    expect(downloader.requested, <String>['large.onnx']);
    expect(run.done.first, 100);
    await run.subscription.cancel();
  });

  test('the check of a file is remembered until the file changes', () async {
    place('small.bin', _small);
    place('large.onnx', _large);
    expect(await repository().readyDirectory(), isNotNull);

    // The same size and time with other bytes: only a hash would notice, and none is made.
    final large = stored('large.onnx');
    final modified = large.lastModifiedSync();
    large
      ..writeAsBytesSync(List<int>.filled(_large.length, 7))
      ..setLastModifiedSync(modified);
    expect(await repository().readyDirectory(), isNotNull);

    large.setLastModifiedSync(modified.add(const Duration(seconds: 5)));
    expect(await repository().readyDirectory(), isNull);
  });

  for (final error in <Exception>[
    // What Android made of a disk that filled up in the middle of a file.
    const FileDownloadConnectionException(),
    const FileDownloadRefusedException(500),
    // The database of the package, or the preferences.
    Exception('database or disk is full (code 13 SQLITE_FULL)'),
  ]) {
    test('$error on a full storage is a full storage', () async {
      final run = _Run(repository().download());
      await downloader.asked(2);
      downloader
        ..room = false
        ..fail('small.bin', error);
      await run.ended.future;
      expect(
        run.error,
        isA<VoiceDownloadException>().having(
          (error) => error.problem,
          'problem',
          VoiceDownloadProblem.noSpace,
        ),
      );
    });
  }

  test('what a failure of the storage tells has no path in it', () async {
    final run = _Run(repository().download());
    await downloader.asked(2);
    downloader.fail('small.bin', FileSystemException('Cannot open', support.path));
    await run.ended.future;
    expect(run.error, isA<VoiceStorageException>());
    expect('${run.error}', isNot(contains(support.path)));
  });
}
