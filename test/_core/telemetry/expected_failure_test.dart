import 'package:anyaudiobook/_core/telemetry/expected_failure.dart';
import 'package:book_reader/book_reader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a book file that cannot be read is expected, a bug is not', () {
    expect(isExpectedFailure(const BookProblemException(BookProblem.damaged)), isTrue);
    expect(isExpectedFailure(StateError('a bug')), isFalse);
  });
}
