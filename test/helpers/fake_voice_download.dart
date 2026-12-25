import 'dart:async';

import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sizes.dart';

/// A repository a test drives by hand: what is added to [arrival] is what the download tells.
class FakeVoiceDownloadRepository implements IVoiceDownloadRepository {
  FakeVoiceDownloadRepository({this.directory, this.left});

  /// The folder of the voices; `null` while they are not there.
  String? directory;

  /// What an earlier run of the app left.
  UnfinishedDownload? left;

  /// The download in progress, or the last one.
  StreamController<int>? arrival;

  /// How many downloads were started.
  int downloads = 0;

  /// Whether the last download is listened to.
  bool get listened => arrival?.hasListener ?? false;

  /// What was asked for, in order.
  final List<String> calls = <String>[];

  /// Fails every pause and removal while set.
  Exception? failure;

  /// Holds every look for the voices until completed.
  Completer<void>? checkGate;

  @override
  Future<String?> readyDirectory() async {
    await checkGate?.future;
    return directory;
  }

  @override
  Future<UnfinishedDownload?> unfinished() async => left;

  @override
  Stream<int> download() {
    downloads++;
    calls.add('download');
    // A test may leave it open: nothing waits for it.
    // ignore: close_sinks
    final controller = StreamController<int>();
    arrival = controller;
    return controller.stream;
  }

  /// The voices have arrived in [directory].
  void finish([String directory = '/support/voices/supertonic-3']) {
    this.directory = directory;
    unawaited(arrival!.close());
  }

  void fail(Object error) {
    final controller = arrival!..addError(error);
    unawaited(controller.close());
  }

  @override
  Future<void> pause() async => _call('pause');

  @override
  void handOver() => calls.add('handOver');

  @override
  void lookAgain() => calls.add('lookAgain');

  @override
  Future<void> remove() async {
    _call('remove');
    directory = null;
  }

  void _call(String name) {
    calls.add(name);
    if (failure case final Exception error) throw error;
  }
}

/// [settle] after a download has ended or was removed. The bloc then waits for a subscription to be
/// cancelled, which the SDK answers outside the fake time of a widget test: without a turn of the
/// real event loop the bloc would wait for ever, and the test with it.
Future<void> settleDownload(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await settle(tester);
}
