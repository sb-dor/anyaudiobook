import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/voice_download/data/file_downloader.dart';

/// A downloader a test drives by hand: a file arrives under [supportDirectory] when the test says.
class FakeFileDownloader implements IFileDownloader {
  FakeFileDownloader(this.supportDirectory);

  final String supportDirectory;

  /// Every file asked for, by its name, in order.
  final List<String> requested = <String>[];

  /// The addresses asked for, in order.
  final List<Uri> addresses = <Uri>[];

  int pauses = 0;
  int resumes = 0;
  int cancels = 0;

  final Map<String, StreamController<FileProgress>> _arriving =
      <String, StreamController<FileProgress>>{};
  final Map<String, String> _places = <String, String>{};

  final Map<int, Completer<void>> _waiting = <int, Completer<void>>{};

  /// Waits until [count] files have been asked for in all.
  Future<void> asked(int count) => requested.length >= count
      ? Future<void>.value()
      : _waiting.putIfAbsent(count, Completer<void>.new).future;

  /// The names of the files that are on their way and listened to.
  Iterable<String> get arriving => _arriving.keys;

  @override
  Stream<FileProgress> download(Uri from, {required String to}) {
    final name = to.split('/').last;
    requested.add(name);
    addresses.add(from);
    _places[name] = '$supportDirectory/$to';
    // Closed by [finish] and [fail]; a test may leave it open.
    // ignore: close_sinks
    final controller = StreamController<FileProgress>();
    _arriving[name] = controller;
    controller.onCancel = () {
      if (_arriving[name] == controller) _arriving.remove(name);
    };
    _waiting.remove(requested.length)?.complete();
    return controller.stream;
  }

  void progress(String name, double fraction) => _arriving[name]!.add(FileProgress(fraction));

  /// The file has arrived with [bytes] in it.
  void finish(String name, List<int> bytes) {
    File(_places[name]!)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
    unawaited(_arriving[name]!.close());
  }

  void fail(String name, Exception error) {
    final controller = _arriving[name]!..addError(error);
    unawaited(controller.close());
  }

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> resume() async => resumes++;

  @override
  Future<void> cancel() async => cancels++;
}
