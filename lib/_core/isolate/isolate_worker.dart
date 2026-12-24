import 'dart:async';
import 'dart:isolate';

/// Runs on the worker isolate for every request. A top-level or static function (or a tear-off
/// of one), so that sending it to the isolate captures nothing.
typedef WorkerHandler<Request extends Object, Response extends Object?> =
    FutureOr<Response> Function(Request request);

/// One long-lived worker isolate that answers typed requests.
///
/// Every request carries an id and gets exactly one answer: the handler's result, its error (the
/// same object, when it can be sent), or an error when the isolate ends. Nothing is left waiting
/// forever.
final class IsolateWorker<Request extends Object, Response extends Object?> {
  IsolateWorker._(this._isolate, this._receive, this._commands);

  /// Starts the isolate and waits [startTimeout] for its command port.
  static Future<IsolateWorker<Request, Response>>
  spawn<Request extends Object, Response extends Object?>(
    WorkerHandler<Request, Response> handler, {
    Duration startTimeout = const Duration(seconds: 5),
    String? debugName,
  }) async {
    final receive = ReceivePort();
    final ready = Completer<SendPort>();
    IsolateWorker<Request, Response>? worker; // set once the handshake is done
    receive.cast<Object?>().listen((message) {
      switch (message) {
        case final SendPort port when !ready.isCompleted:
          ready.complete(port);
        case (final int id, final Object? value, null):
          worker?._answer(id, value);
        case (final int id, final Object error, final StackTrace stackTrace):
          worker?._answerError(id, error, stackTrace);
        case [final Object? error, final Object? stack]: // onError: two strings, then exit
          final remote = RemoteError('$error', '$stack');
          worker?._fail(remote, remote.stackTrace);
        case null: // onExit
          if (!ready.isCompleted) ready.completeError(StateError('The isolate exited at start'));
          receive.close(); // an open port keeps this isolate alive
          worker?._fail(StateError('The isolate exited'));
      }
    });
    final Isolate isolate;
    try {
      isolate = await Isolate.spawn<(SendPort, WorkerHandler<Request, Response>)>(
        _main<Request, Response>,
        (receive.sendPort, handler),
        onError: receive.sendPort,
        onExit: receive.sendPort,
        debugName: debugName,
      );
    } on Object {
      receive.close();
      rethrow;
    }
    try {
      final commands = await ready.future.timeout(startTimeout);
      return worker = IsolateWorker._(isolate, receive, commands);
    } on Object {
      isolate.kill(priority: Isolate.immediate);
      receive.close();
      rethrow;
    }
  }

  static void _main<Request extends Object, Response extends Object?>(
    (SendPort, WorkerHandler<Request, Response>) argument,
  ) {
    final (toOwner, handler) = argument;
    final commands = ReceivePort();
    toOwner.send(commands.sendPort);
    commands.cast<Object?>().listen((message) async {
      if (message case (final int id, final Request request)) {
        try {
          toOwner.send((id, await handler(request), null));
        } on Object catch (error, stackTrace) {
          // One bad request does not end the worker.
          try {
            toOwner.send((id, error, stackTrace));
          } on Object {
            // The error holds something that cannot be sent (a port, a socket): send its text.
            toOwner.send((id, RemoteError('$error', '$stackTrace'), stackTrace));
          }
        }
      } else {
        commands.close(); // stop: with no open port left, the isolate ends after this event
      }
    });
  }

  final Isolate _isolate;
  final ReceivePort _receive;
  final SendPort _commands;
  final Map<int, Completer<Response>> _pending = <int, Completer<Response>>{};
  int _nextId = 0;
  bool _closed = false;

  /// Whether the worker takes no more requests: [close] was called, or its isolate died.
  bool get isClosed => _closed;

  /// Sends [request]; completes with the handler's result.
  ///
  /// Fails with a [TimeoutException] when the answer takes longer than [timeout], which counts the
  /// requests before it too. The handler goes on: if it is stuck, [close] the worker.
  Future<Response> request(Request request, {Duration? timeout}) {
    if (_closed) return Future<Response>.error(StateError('The worker is closed'));
    final id = _nextId++;
    final completer = _pending[id] = Completer<Response>();
    _commands.send((id, request));
    if (timeout == null) return completer.future;
    return completer.future.timeout(
      timeout,
      onTimeout: () {
        _pending.remove(id);
        throw TimeoutException('No answer to request $id', timeout);
      },
    );
  }

  void _answer(int id, Object? value) => _pending.remove(id)?.complete(value as Response);

  void _answerError(int id, Object error, StackTrace stackTrace) =>
      _pending.remove(id)?.completeError(error, stackTrace);

  void _fail(Object error, [StackTrace? stackTrace]) {
    _closed = true;
    final pending = _pending.values.toList();
    _pending.clear();
    for (final completer in pending) {
      completer.completeError(error, stackTrace);
    }
  }

  /// Asks the isolate to stop, waits [grace] for it to finish, then kills it.
  Future<void> close({Duration grace = const Duration(seconds: 2)}) async {
    if (_closed) return;
    _closed = true;
    final exited = ReceivePort();
    _isolate.addOnExitListener(exited.sendPort);
    _commands.send(null);
    try {
      await exited.first.timeout(grace);
    } on TimeoutException {
      // A handler in a long synchronous loop never returns to the event loop, so plain kill()
      // would wait forever: immediate stops it at once.
      _isolate.kill(priority: Isolate.immediate);
    } finally {
      exited.close();
      _receive.close();
      _fail(StateError('The worker is closed'));
    }
  }
}
