import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the seven files make up the size the app speaks of', () {
    expect(voiceFiles, hasLength(7));
    expect(voiceFiles.map((file) => file.name).toSet(), hasLength(7));
    expect(voiceFiles.fold<int>(0, (sum, file) => sum + file.bytes), voiceBytes);
    expect(voiceBytes, 145295768);
    for (final file in voiceFiles) {
      expect(file.sha256, matches(RegExp(r'^[0-9a-f]{64}$')));
    }
  });
}
