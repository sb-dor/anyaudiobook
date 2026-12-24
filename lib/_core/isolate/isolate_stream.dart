import 'dart:async';
import 'dart:isolate';

/// Runs [job] on a new isolate and streams the values it emits.
///
/// The stream ends when [job]'s stream is done, fails with its error (the same object, when it
/// can be sent), and fails with a [RemoteError] when the isolate dies of an uncaught error.
/// Cancelling the subscription kills the isolate. Like `Isolate.run`, [job] must capture only
/// what it needs: a top-level or static function, or a closure over local variables.
///
/// The isolate does not wait for the listener: while the subscription is paused, its values are
/// buffered here.
Stream<T> isolateStream<T>(Stream<T> Function() job, {String? debugName}) {
  final controller = StreamController<T>();
  RawReceivePort? port;
  Isolate? isolate;
  var cancelled = false;

  void close() {
    port?.close(); // an open port keeps this isolate alive
    port = null;
  }

  controller
    ..onListen = () async {
      final receive = port = RawReceivePort()
        ..handler = (message) {
          switch (message) {
            case (final T value,):
              controller.add(value);
            case (final Object error, final StackTrace stackTrace):
              controller.addError(error, stackTrace);
            case [final Object? error, final Object? stack]: // onError: two strings, then exit
              final remote = RemoteError('$error', '$stack');
              controller.addError(remote, remote.stackTrace);
            case null: // onExit: every value was sent before it
              close();
              unawaited(controller.close());
          }
        };
      try {
        isolate = await Isolate.spawn<(SendPort, Stream<T> Function())>(
          _run<T>,
          (receive.sendPort, job),
          onError: receive.sendPort,
          onExit: receive.sendPort,
          debugName: debugName,
        );
        if (cancelled) isolate?.kill(priority: Isolate.immediate);
      } on Object catch (error, stackTrace) {
        close();
        controller.addError(error, stackTrace);
        unawaited(controller.close());
      }
    }
    ..onCancel = () {
      cancelled = true;
      // Nobody listens any more: stop the work.
      isolate?.kill(priority: Isolate.immediate);
      close();
    };
  return controller.stream;
}

/// The isolate's entry point: sends every value as a one-element record and an error as
/// `(error, stackTrace)`, then ends the isolate. `Isolate.exit` ends it even when the job left a
/// timer or an open port behind, and its `onExit` message tells the owner the stream is done.
Future<void> _run<T>((SendPort, Stream<T> Function()) argument) async {
  final (port, job) = argument;
  try {
    await for (final value in job()) {
      port.send((value,));
    }
  } on Object catch (error, stackTrace) {
    try {
      port.send((error, stackTrace));
    } on Object {
      // The error holds something that cannot be sent (a port, a socket): send its text.
      port.send((RemoteError('$error', '$stackTrace'), stackTrace));
    }
  }
  Isolate.exit();
}
