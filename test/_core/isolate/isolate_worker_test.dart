import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:anyaudiobook/_core/isolate/isolate_worker.dart';
import 'package:flutter_test/flutter_test.dart';

// The handlers are top-level, so that they capture nothing.
int _asked = 0;

/// Counts its requests: the count lives as long as the isolate.
(int, int) _double(int value) => (++_asked, value * 2);

int _failOnOdd(int value) => value.isOdd ? throw FormatException('odd', null, value) : value;

int _failWithPort(int _) => throw _PortError(ReceivePort());

Future<int> _dieLater(int _) {
  Timer.run(() => throw StateError('nobody waits for this'));
  return Completer<int>().future;
}

Future<int> _slowly(int value) async {
  await Future<void>.delayed(const Duration(milliseconds: 50));
  return value;
}

/// Tells its own port to whoever registered [name], then never comes back.
int _spin(String name) {
  IsolateNameServer.lookupPortByName(name)!.send(Isolate.current.controlPort);
  while (true) {}
}

final class _PortError implements Exception {
  const _PortError(this.port);

  /// Cannot be sent to another isolate.
  final ReceivePort port;

  @override
  String toString() => 'PortError';
}

void main() {
  test('answers every request with its own result, from one isolate', () async {
    final worker = await IsolateWorker.spawn(_double);
    addTearDown(worker.close);

    final answers = await [for (var i = 0; i < 5; i++) worker.request(i)].wait;

    expect(answers, <(int, int)>[(1, 0), (2, 2), (3, 4), (4, 6), (5, 8)]);
  });

  test('an error of the handler arrives as it is, and the worker goes on', () async {
    final worker = await IsolateWorker.spawn(_failOnOdd);
    addTearDown(worker.close);

    await expectLater(
      worker.request(3),
      throwsA(isA<FormatException>().having((error) => error.offset, 'offset', 3)),
    );
    expect(worker.isClosed, isFalse);
    expect(await worker.request(4), 4);
  });

  test('an error that cannot be sent arrives as its text', () async {
    final worker = await IsolateWorker.spawn(_failWithPort);
    addTearDown(worker.close);

    await expectLater(
      worker.request(0),
      throwsA(isA<RemoteError>().having((error) => '$error', 'text', contains('PortError'))),
    );
  });

  test('an uncaught error ends the worker and fails what waits', () async {
    final worker = await IsolateWorker.spawn(_dieLater);

    await expectLater(worker.request(0), throwsA(isA<RemoteError>()));
    expect(worker.isClosed, isTrue);
    await expectLater(worker.request(1), throwsStateError);
    await worker.close();
  });

  test('a request that is not answered in time fails, and its late answer is dropped', () async {
    final worker = await IsolateWorker.spawn(_slowly);
    addTearDown(worker.close);

    await expectLater(
      worker.request(7, timeout: const Duration(milliseconds: 1)),
      throwsA(isA<TimeoutException>()),
    );
    expect(worker.isClosed, isFalse);
    expect(await worker.request(8, timeout: const Duration(seconds: 10)), 8);
  });

  test('close lets the running request finish', () async {
    final worker = await IsolateWorker.spawn(_slowly);

    final answer = worker.request(7);
    await worker.close();

    expect(await answer, 7);
    await expectLater(worker.request(8), throwsStateError);
  });

  test('close ends an isolate that does not come back, and fails what waits', () async {
    final told = ReceivePort();
    addTearDown(told.close);
    IsolateNameServer.registerPortWithName(told.sendPort, 'worker spin');
    addTearDown(() => IsolateNameServer.removePortNameMapping('worker spin'));
    final worker = await IsolateWorker.spawn(_spin);

    final answer = expectLater(worker.request('worker spin'), throwsStateError);
    final isolate = Isolate(await told.first as SendPort);
    final exit = ReceivePort();
    addTearDown(exit.close);
    isolate.addOnExitListener(exit.sendPort);
    await worker.close(grace: const Duration(milliseconds: 10));

    await answer;
    // Completes only when the isolate is gone; otherwise the test times out.
    await exit.first;
  });
}
