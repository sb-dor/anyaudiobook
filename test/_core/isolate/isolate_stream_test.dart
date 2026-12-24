import 'dart:isolate';
import 'dart:ui';

import 'package:anyaudiobook/_core/isolate/isolate_stream.dart';
import 'package:flutter_test/flutter_test.dart';

// Top-level, so that the closures capture nothing but their arguments.
Stream<int> Function() _count(int to) => () async* {
  for (var i = 0; i < to; i++) {
    yield i;
  }
};

Stream<int> _failAfterOne() async* {
  yield 1;
  throw const FormatException('broken');
}

/// Tells its own port to whoever registered [name], then never comes back.
Stream<int> Function() _spin(String name) => () async* {
  IsolateNameServer.lookupPortByName(name)!.send(Isolate.current.controlPort);
  while (true) {}
};

void main() {
  test('values arrive in order and the stream ends', () async {
    expect(await isolateStream(_count(100)).toList(), List<int>.generate(100, (i) => i));
  });

  test('an error arrives as it is, after the values before it, and ends the stream', () async {
    await expectLater(
      isolateStream(_failAfterOne),
      emitsInOrder(<Object>[1, emitsError(isFormatException), emitsDone]),
    );
  });

  test('cancelling ends the isolate, even in the middle of its work', () async {
    final told = ReceivePort();
    addTearDown(told.close);
    IsolateNameServer.registerPortWithName(told.sendPort, 'spin');
    addTearDown(() => IsolateNameServer.removePortNameMapping('spin'));

    final subscription = isolateStream(_spin('spin')).listen((_) {});
    final isolate = Isolate(await told.first as SendPort);
    final exit = ReceivePort();
    addTearDown(exit.close);
    isolate.addOnExitListener(exit.sendPort);
    await subscription.cancel();

    // Completes only when the isolate is gone; otherwise the test times out.
    await exit.first;
  });
}
