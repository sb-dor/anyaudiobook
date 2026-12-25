import 'dart:io';

import 'package:anyaudiobook/voice_download/data/free_space.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the free space is what the system says of the disk', () async {
    final folder = Directory.systemTemp.path;
    final said = await Process.run('df', <String>['-Pk', folder]);
    final kilobytes = int.parse('${said.stdout}'.trim().split('\n').last.split(RegExp(r'\s+'))[3]);

    // Other programs write meanwhile.
    expect(freeSpaceOf(folder), closeTo(kilobytes * 1024, 1024 * 1024 * 1024));
  });

  test('a folder that is not there has no answer', () {
    expect(freeSpaceOf('${Directory.systemTemp.path}/not there/книга'), isNull);
  });
}
