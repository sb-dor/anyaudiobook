import 'dart:io';
import 'dart:math';

import 'package:anyaudiobook/voice_download/data/free_space.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the free space is what the system says of the disk', () async {
    final folder = Directory.systemTemp.path;
    Future<int> said() async {
      final answer = await Process.run('df', <String>['-Pk', folder]);
      return int.parse('${answer.stdout}'.trim().split('\n').last.split(RegExp(r'\s+'))[3]) * 1024;
    }

    final before = await said();
    final free = freeSpaceOf(folder);
    final after = await said();
    // Other programs write meanwhile.
    const others = 32 * 1024 * 1024;
    expect(free, inInclusiveRange(min(before, after) - others, max(before, after) + others));
  });

  test('a folder that is not there has no answer', () {
    expect(freeSpaceOf('${Directory.systemTemp.path}/not there/книга'), isNull);
  });
}
