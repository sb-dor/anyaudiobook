import 'dart:async';
import 'dart:io';

import 'package:database/database.dart';
import 'package:flutter_test/flutter_test.dart';

/// The database as the app opens it: a path, an isolate of its own.
void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('database_defaults'));
  tearDown(() => directory.deleteSync(recursive: true));

  test('opens its file in the folder it is given', () async {
    final database = AppDatabase.defaults(
      name: 'there',
      directory: directory.path,
      temporaryDirectory: directory.path,
    );

    await database.select(database.books).get();
    await database.close();

    expect(File('${directory.path}/there.sqlite').existsSync(), isTrue);
  });

  test('a folder that cannot be made fails queries and watched ones, and nothing else', () async {
    File('${directory.path}/taken').writeAsStringSync('');
    final uncaught = <Object>[];
    final failures = Completer<List<Object>>();

    runZonedGuarded(() async {
      final database = AppDatabase.defaults(
        name: 'nowhere',
        directory: '${directory.path}/taken/inner',
        temporaryDirectory: directory.path,
      );
      final caught = <Object>[];
      try {
        await database.select(database.books).get();
      } on Object catch (error) {
        caught.add(error);
      }
      try {
        await database.select(database.books).watch().first;
      } on Object catch (error) {
        caught.add(error);
      }
      failures.complete(caught);
    }, (error, _) => uncaught.add(error));

    final caught = await failures.future;
    await pumpEventQueue();

    expect(uncaught, isEmpty);
    expect(caught, hasLength(2));
    expect(caught, everyElement(isA<DatabaseException>()));
    expect('$caught', isNot(contains(directory.path)));
  });
}
