import 'dart:async';

import 'package:anyaudiobook/voice_download/bloc/voice_download_bloc.dart';
import 'package:anyaudiobook/voice_download/data/file_downloader.dart';
import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_voice_download.dart';

const String _directory = '/support/voices/supertonic-3';

/// Keeps what the blocs report.
final class _Observer extends BlocObserver {
  final List<Object> errors = <Object>[];

  @override
  void onError(BlocBase<Object?> bloc, Object error, StackTrace stackTrace) {
    errors.add(error);
    super.onError(bloc, error, stackTrace);
  }
}

void main() {
  late FakeVoiceDownloadRepository repository;
  late VoiceDownloadBloc bloc;
  late _Observer observer;

  setUp(() {
    final (transformer, previous) = (Bloc.transformer, Bloc.observer);
    Bloc.transformer = sequential<Object?>();
    Bloc.observer = observer = _Observer();
    addTearDown(() {
      Bloc.transformer = transformer;
      Bloc.observer = previous;
    });
    repository = FakeVoiceDownloadRepository();
    bloc = VoiceDownloadBloc(repository: repository);
    addTearDown(() => bloc.close());
  });

  /// Lets every event that is queued, and what it brings about, run.
  Future<void> settle() => pumpEventQueue();

  Future<void> add(VoiceDownloadEvent event) {
    bloc.add(event);
    return settle();
  }

  Future<void> arrive(int done) {
    repository.arrival!.add(done);
    return settle();
  }

  VoicesOnDevice downloading(int done) => VoicesOnDevice.downloading(done: done, total: voiceBytes);
  VoicesOnDevice paused(int done) => VoicesOnDevice.paused(done: done, total: voiceBytes);

  test('a download goes from the first byte to the folder', () async {
    expect(bloc.state.data, const VoicesOnDevice.missing());
    final states = <VoiceDownloadState>[];
    bloc.stream.listen(states.add);

    await add(const VoiceDownloadEvent.start());
    await arrive(58000000);
    expect(bloc.state, VoiceDownloadState.processing(data: downloading(58000000)));
    repository.finish();
    await settle();

    expect(states, <VoiceDownloadState>[
      VoiceDownloadState.processing(data: downloading(0)),
      VoiceDownloadState.processing(data: downloading(58000000)),
      const VoiceDownloadState.successful(data: VoicesOnDevice.ready(directory: _directory)),
      const VoiceDownloadState.idle(data: VoicesOnDevice.ready(directory: _directory)),
    ]);
  });

  test('a pause keeps the count, and the start goes on from it', () async {
    await add(const VoiceDownloadEvent.start());
    await arrive(58000000);
    // Told as the tap comes: the tap counts.
    repository.arrival!.add(59000000);
    await add(const VoiceDownloadEvent.pause());
    expect(bloc.state, VoiceDownloadState.idle(data: paused(58000000)));
    expect(repository.listened, isFalse);

    await add(const VoiceDownloadEvent.start());
    expect(bloc.state, VoiceDownloadState.processing(data: downloading(58000000)));
    expect(repository.calls, <String>['download', 'pause', 'download']);
  });

  test('only a download under way hears of the app leaving and coming back', () async {
    await add(const VoiceDownloadEvent.left());
    await add(const VoiceDownloadEvent.returned());
    expect(repository.calls, isEmpty);
    await add(const VoiceDownloadEvent.start());
    await arrive(58000000);
    await add(const VoiceDownloadEvent.left());
    expect(repository.calls, <String>['download', 'handOver']);
    await add(const VoiceDownloadEvent.returned());
    expect(repository.calls, <String>['download', 'handOver', 'lookAgain']);
    expect(bloc.state, VoiceDownloadState.processing(data: downloading(58000000)));
    await add(const VoiceDownloadEvent.pause());
    await add(const VoiceDownloadEvent.left());
    await add(const VoiceDownloadEvent.returned());
    expect(repository.calls, <String>['download', 'handOver', 'lookAgain', 'pause']);
  });

  test('quick taps end in the state of the last one', () async {
    bloc
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.pause())
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.pause())
      ..add(const VoiceDownloadEvent.pause());
    await settle();
    expect(bloc.state.data, paused(0));
    expect(repository.calls, <String>['download', 'pause', 'download', 'pause']);

    bloc
      ..add(const VoiceDownloadEvent.start())
      ..add(const VoiceDownloadEvent.remove())
      ..add(const VoiceDownloadEvent.start());
    await settle();
    expect(bloc.state.data, downloading(0));
    expect(repository.calls.skip(4), <String>['download', 'remove', 'download']);

    bloc
      ..add(const VoiceDownloadEvent.pause())
      ..add(const VoiceDownloadEvent.remove());
    await settle();
    expect(bloc.state, const VoiceDownloadState.idle(data: VoicesOnDevice.missing()));
  });

  test('removing stops the download, and nothing it still tells counts', () async {
    await add(const VoiceDownloadEvent.start());
    repository.arrival!.add(1000);
    bloc.add(const VoiceDownloadEvent.remove());
    await settle();

    expect(repository.listened, isFalse);
    expect(bloc.state.data, const VoicesOnDevice.missing());
  });

  for (final (error, problem) in <(Object, VoiceDownloadProblem)>[
    (const VoiceDownloadException(VoiceDownloadProblem.noSpace), VoiceDownloadProblem.noSpace),
    (const VoiceDownloadException(VoiceDownloadProblem.damaged), VoiceDownloadProblem.damaged),
    (
      const VoiceDownloadException(VoiceDownloadProblem.noConnection),
      VoiceDownloadProblem.noConnection,
    ),
    // Nothing the user's connection could be blamed for.
    (const FileDownloadRefusedException(500), VoiceDownloadProblem.other),
    (const VoiceStorageException(13), VoiceDownloadProblem.other),
    (StateError('files missing'), VoiceDownloadProblem.other),
  ]) {
    test('$error is shown as $problem and can be tried again', () async {
      await add(const VoiceDownloadEvent.start());
      final states = <VoiceDownloadState>[];
      bloc.stream.listen(states.add);
      repository.fail(error);
      await settle();

      final failed = VoicesOnDevice.failed(problem: problem);
      expect(states, <VoiceDownloadState>[
        VoiceDownloadState.error(data: failed, error: error),
        VoiceDownloadState.idle(data: failed),
      ]);
      expect(observer.errors, <Object>[error]);

      await add(const VoiceDownloadEvent.start());
      expect(bloc.state.data, downloading(0));
      expect(repository.downloads, 2);
    });
  }

  test('a pause that fails is told, and the download can go on', () async {
    await add(const VoiceDownloadEvent.start());
    await arrive(1000);
    repository.failure = Exception('no');
    await add(const VoiceDownloadEvent.pause());
    expect(bloc.state, VoiceDownloadState.idle(data: paused(1000)));
    expect(observer.errors, hasLength(1));

    await add(const VoiceDownloadEvent.start());
    expect(repository.downloads, 2);
  });

  test('a removal that fails can be tried again', () async {
    repository
      ..directory = _directory
      ..failure = const VoiceStorageException(1);
    await add(const VoiceDownloadEvent.check());
    await add(const VoiceDownloadEvent.remove());
    expect(bloc.state.data, const VoicesOnDevice.ready(directory: _directory));
    expect(observer.errors, hasLength(1));
  });

  group('when the app starts', () {
    test('voices that are there are ready', () async {
      repository.directory = _directory;
      await add(const VoiceDownloadEvent.check());
      expect(
        bloc.state,
        const VoiceDownloadState.idle(data: VoicesOnDevice.ready(directory: _directory)),
      );
      await add(const VoiceDownloadEvent.start());
      expect(repository.downloads, 0);
    });

    test('nothing is downloaded that was not asked for', () async {
      await add(const VoiceDownloadEvent.check());
      expect(bloc.state, const VoiceDownloadState.idle(data: VoicesOnDevice.missing()));
      expect(repository.downloads, 0);
    });

    test('a download that was under way goes on', () async {
      repository.left = const UnfinishedDownload(done: 58000000, paused: false);
      await add(const VoiceDownloadEvent.check());
      expect(bloc.state, VoiceDownloadState.processing(data: downloading(58000000)));
      expect(repository.downloads, 1);
    });

    test('a paused one stays paused until it is started', () async {
      repository.left = const UnfinishedDownload(done: 58000000, paused: true);
      await add(const VoiceDownloadEvent.check());
      expect(bloc.state, VoiceDownloadState.idle(data: paused(58000000)));
      expect(repository.downloads, 0);

      await add(const VoiceDownloadEvent.start());
      expect(bloc.state, VoiceDownloadState.processing(data: downloading(58000000)));
      expect(repository.calls, <String>['download']);
    });
  });

  for (final (what, queued) in <(String, VoiceDownloadEvent?)>[
    ('the check at the start', null),
    ('the check, with a tap behind it', const VoiceDownloadEvent.start()),
  ]) {
    test('closing the bloc ends $what', () async {
      repository
        ..left = queued == null ? const UnfinishedDownload(done: 5, paused: false) : null
        ..checkGate = Completer<void>();
      bloc.add(const VoiceDownloadEvent.check());
      if (queued != null) bloc.add(queued);
      await pumpEventQueue();

      final closed = bloc.close();
      repository.checkGate!.complete();
      await closed;
      await pumpEventQueue();

      // Nobody would hear it, and what it tells would be an error.
      expect(repository.downloads, 0);
      expect(observer.errors, isEmpty);
    });
  }

  test('closing the bloc leaves the download to the system', () async {
    await add(const VoiceDownloadEvent.start());
    await bloc.close();
    expect(repository.listened, isFalse);
    expect(repository.calls, <String>['download']);
  });
}
