import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tells the system that the app is at work, so that it is not slowed down behind other windows.
abstract interface class IWorkActivity {
  Future<void> begin();

  Future<void> end();
}

/// Asks macOS for full speed. The other systems do not slow down an app that plays.
///
/// Without it macOS made sentences 5 to 7 times slower as soon as the app was in the background and
/// not playing: see `docs/voice-test.md`.
final class WorkActivity implements IWorkActivity {
  const WorkActivity();

  /// Answered in `macos/Runner/MainFlutterWindow.swift`.
  static const MethodChannel _channel = MethodChannel('anyaudiobook/work_activity');

  @override
  Future<void> begin() => _tell('begin');

  @override
  Future<void> end() => _tell('end');

  Future<void> _tell(String method) async {
    if (defaultTargetPlatform != TargetPlatform.macOS) return;
    await _channel.invokeMethod<void>(method);
  }
}
