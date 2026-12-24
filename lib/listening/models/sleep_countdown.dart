import 'dart:async';

import 'package:clock/clock.dart';

/// Counts a time down, but only while it is told to [run].
final class SleepCountdown {
  /// [onOver] is called when the time is up.
  SleepCountdown({required this._onOver});

  final void Function() _onOver;
  Duration? _left;
  Stopwatch? _running;
  Timer? _timer;

  /// Whether the time is up.
  bool get isOver => _isOver;
  bool _isOver = false;

  /// Starts anew with [length], held; `null` for none.
  void set(Duration? length) {
    hold();
    _left = length;
    _isOver = false;
  }

  /// Lets the time run, if there is any left.
  void run() {
    final left = _left;
    if (left == null || _isOver || _timer != null) return;
    _running = clock.stopwatch()..start();
    _timer = Timer(left, () {
      _timer = null;
      _isOver = true;
      _onOver();
    });
  }

  /// Stops the time until the next [run].
  void hold() {
    if (_timer == null) return;
    _timer?.cancel();
    _timer = null;
    final left = _left! - _running!.elapsed;
    _left = left.isNegative ? Duration.zero : left;
  }
}
