import 'dart:async';

/// Saves the places in the books behind the buttons, one at a time. While one is being saved only
/// the newest of each book waits, so the last one always stays.
final class PlaceWriter {
  PlaceWriter({required this._save, required this._onError});

  final Future<void> Function(int bookId, int sentence, {bool finished}) _save;
  final void Function(Object error, StackTrace stackTrace) _onError;

  final Map<int, ({int sentence, bool finished})> _waiting =
      <int, ({int sentence, bool finished})>{};
  Future<void> _work = Future<void>.value();
  bool _isSaving = false;

  /// Completes when everything written so far is saved.
  Future<void> get done => _work;

  void write(int bookId, int sentence, {required bool finished}) {
    _waiting[bookId] = (sentence: sentence, finished: finished);
    if (!_isSaving) _work = _saveAll();
  }

  Future<void> _saveAll() async {
    _isSaving = true;
    while (_waiting.isNotEmpty) {
      final bookId = _waiting.keys.first;
      final place = _waiting.remove(bookId)!;
      try {
        await _save(bookId, place.sentence, finished: place.finished);
      } on Object catch (error, stackTrace) {
        // The next sentence tries again.
        _onError(error, stackTrace);
      }
    }
    _isSaving = false;
  }
}
