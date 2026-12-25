import 'dart:io';

import 'package:anyaudiobook/voice_download/data/pieced_file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;
  late PiecedFile file;

  final content = List<int>.generate(25, (index) => index);

  setUp(() {
    folder = Directory.systemTemp.createTempSync('pieced_file_test');
    file = PiecedFile(path: '${folder.path}/one', bytes: 25, pieceBytes: 10);
  });

  tearDown(() => folder.deleteSync(recursive: true));

  List<int> piece(int index) {
    final (first, last) = file.rangeOf(index);
    return content.sublist(first, last + 1);
  }

  void put(int index, [List<int>? bytes]) =>
      file.pieceAt(index).writeAsBytesSync(bytes ?? piece(index));

  Future<void> join() async {
    await file.joinTo('${folder.path}/there/one');
    expect(File('${folder.path}/there/one').readAsBytesSync(), content);
    expect(folder.listSync().whereType<File>(), isEmpty, reason: 'no piece is left');
  }

  test('the ranges cover the file, the last one shorter', () {
    expect(
      <(int, int)>[for (var i = 0; i < file.count; i++) file.rangeOf(i)],
      <(int, int)>[(0, 9), (10, 19), (20, 24)],
    );
  });

  test('pieces are put together in order', () async {
    expect(await file.missing(), <int>{0, 1, 2});
    <int>[2, 0, 1].forEach(put);
    expect(await file.missing(), isEmpty);
    await join();
  });

  test('a piece of the wrong length is missing', () async {
    put(0, <int>[1, 2, 3]);
    put(1);
    put(2, content);
    expect(await file.missing(), <int>{0, 2});
    expect(file.pieceAt(0).existsSync(), isFalse);
    expect(file.pieceAt(2).existsSync(), isFalse);
  });

  // The first piece as a kill leaves it while the others are being added.
  for (final (length, left, missing, moment) in <(int, List<int>, Set<int>, String)>[
    (10, <int>[1, 2], <int>{}, 'before the first byte'),
    (14, <int>[1, 2], <int>{}, 'in the middle of a piece'),
    (20, <int>[1, 2], <int>{}, 'before the added piece is deleted'),
    (20, <int>[2], <int>{}, 'between two pieces'),
    (23, <int>[2], <int>{}, 'in the last piece'),
    (25, <int>[2], <int>{}, 'before the last piece is deleted'),
    (25, <int>[], <int>{}, 'before the file is moved to its place'),
    (14, <int>[2], <int>{1}, 'and a piece is gone'),
  ]) {
    test('a kill while joining, $moment, costs nothing that is here', () async {
      put(0, content.sublist(0, length));
      left.forEach(put);
      expect(await file.missing(), missing);
      missing.forEach(put);
      await join();
    });
  }

  test('a whole file in the place of a piece is taken as the file', () async {
    put(0);
    put(1, content);
    expect(await file.accept(0), PieceArrival.right);
    expect(await file.accept(1), PieceArrival.whole);
    expect(await file.missing(), isEmpty);
    await join();
  });

  test('anything else is deleted', () async {
    put(1, <int>[1, 2, 3]);
    expect(await file.accept(1), PieceArrival.wrong);
    expect(file.pieceAt(1).existsSync(), isFalse);
    expect(await file.accept(2), PieceArrival.wrong, reason: 'it is not even here');
  });
}
