import 'dart:async';
import 'dart:io';

import 'package:anyaudiobook/_core/widget/app_error.dart';
import 'package:anyaudiobook/initialization/data/initialize_dependencies.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the app writes to the console of errors.
class CapturedStderr implements Stdout {
  final StringBuffer text = StringBuffer();

  @override
  void writeln([Object? object = '']) => text.writeln(object);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory directory;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('database_step');
    // A file where a folder is needed.
    File('${directory.path}/taken').writeAsStringSync('');
  });

  tearDown(() => directory.deleteSync(recursive: true));

  Future<Directory> cannotBeCreated() =>
      Directory('${directory.path}/taken/inner').create(recursive: true);

  /// Starts the app as far as the database, and gives what the start failed with, what was thrown
  /// past it and what was written to the console.
  Future<(Object, List<Object>, String)> start({
    required Future<Directory> Function() support,
    required Future<Directory> Function() temporary,
  }) async {
    final uncaught = <Object>[];
    // It only collects text: there is nothing to close.
    // ignore: close_sinks
    final console = CapturedStderr();
    final failure = Completer<Object>();
    IOOverrides.runZoned(
      () => runZonedGuarded(() async {
        try {
          await $initializeDependencies(
            steps: <String, InitializationStep>{
              'Database': databaseStep(supportDirectory: support, temporaryDirectory: temporary),
            },
          );
          failure.complete('the start did not fail');
        } on Object catch (error, stackTrace) {
          failure.complete('$error\n$stackTrace');
        }
      }, (error, _) => uncaught.add(error)),
      stderr: () => console,
    );
    final error = await failure.future;
    // What nothing awaits has had its turn after an event of the loop.
    await pumpEventQueue();
    return (error, uncaught, console.text.toString());
  }

  Future<Directory> there() async => directory;

  for (final (which, supportThere, temporaryThere) in <(String, bool, bool)>[
    ('database', false, true),
    ('temporary', true, false),
  ]) {
    test('a $which folder that cannot be created is one failed start, without its path', () async {
      final (error, uncaught, console) = await start(
        support: supportThere ? there : cannotBeCreated,
        temporary: temporaryThere ? there : cannotBeCreated,
      );

      expect(uncaught, isEmpty);
      expect('$error', contains('Initialization failed at step "Database"'));
      expect('$error', contains('OS error 20'));
      expect('$error', isNot(contains(directory.path)));
      expect(console, contains('OS error 20'));
      expect(console, isNot(contains(directory.path)));
    });
  }

  testWidgets('the start screen shows the failure', (tester) async {
    const error = InitializationException('Database', StorageFolderException('SomeError', 13));

    await tester.pumpWidget(const AppError(error: error));

    expect(
      find.text(
        'Initialization failed at step "Database": StorageFolderException(SomeError, OS error 13)',
      ),
      findsOneWidget,
    );
  });
}
