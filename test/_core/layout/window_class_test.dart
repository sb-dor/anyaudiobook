import 'package:anyaudiobook/_core/layout/window_class.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (width, expected) in <(double, WindowClass)>[
    (0, WindowClass.compact),
    (599, WindowClass.compact),
    (600, WindowClass.medium),
    (840, WindowClass.expanded),
    (1200, WindowClass.large),
    (1600, WindowClass.extraLarge),
  ]) {
    test('$width is $expected', () => expect(WindowClass.of(width), expected));
  }
}
