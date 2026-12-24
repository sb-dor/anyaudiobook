import 'package:meta/meta.dart';

/// One file of the voices, as it has to arrive.
@immutable
final class VoiceFile {
  const VoiceFile({required this.name, required this.bytes, required this.sha256});

  final String name;
  final int bytes;

  /// The SHA-256 of the content, in lowercase hex.
  final String sha256;
}

/// The files all ten voices are made with, 145 MB together. They belong to one pinned version of
/// the model: another version has another address, other sizes and other checksums.
const List<VoiceFile> voiceFiles = <VoiceFile>[
  VoiceFile(
    name: 'duration_predictor.int8.onnx',
    bytes: 3700147,
    sha256: 'c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db',
  ),
  VoiceFile(
    name: 'text_encoder.int8.onnx',
    bytes: 36416150,
    sha256: 'c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff',
  ),
  VoiceFile(
    name: 'vector_estimator.int8.onnx',
    bytes: 78400833,
    sha256: '20cd86fa5c6effedfda0e7cffe5b0569ca401c440a0c3a1d72bf39286c0db3fd',
  ),
  VoiceFile(
    name: 'vocoder.int8.onnx',
    bytes: 25991073,
    sha256: 'e923d60f53f95eb1ce235f1dc33ec56d9c057823c96fa6f8acf98f32b0da6152',
  ),
  VoiceFile(
    name: 'voice.bin',
    bytes: 517168,
    sha256: '67d5209b0ee8ce6c74105ffbe12fe6a7628aea3b4ba2fcb308a4a67938a93ce8',
  ),
  VoiceFile(
    name: 'unicode_indexer.bin',
    bytes: 262144,
    sha256: '8402ca48e5189a8950138580b0fff64db6f072f24ac07cd54ba8b2fbb9883b30',
  ),
  VoiceFile(
    name: 'tts.json',
    bytes: 8253,
    sha256: '42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09',
  ),
];

/// The size of all [voiceFiles].
const int voiceBytes = 145295768;

/// [bytes] in megabytes, as the app speaks of a size.
int megabytesOf(int bytes) => bytes ~/ 1000000;

/// The size of the voices, as the app speaks of it.
final int voiceMegabytes = megabytesOf(voiceBytes);
