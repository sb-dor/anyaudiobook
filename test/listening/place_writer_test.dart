import 'package:anyaudiobook/listening/data/place_writer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('goes on saving after a save that fails at once', () async {
    final errors = <Object>[];
    final saved = <int>[];
    var fails = true;
    final places = PlaceWriter(
      // Not async on purpose: it throws before there is a future.
      save: (bookId, sentence, {finished = false}) {
        if (fails) throw StateError('at once');
        saved.add(sentence);
        return Future<void>.value();
      },
      onError: (error, _) => errors.add(error),
    )..write(1, 1, finished: false);
    await places.done;
    expect(errors, hasLength(1));

    fails = false;
    places.write(1, 2, finished: false);
    await places.done;
    places.write(1, 3, finished: false);
    await places.done;
    expect(saved, [2, 3]);
  });
}
