import 'package:flutter/widgets.dart' show Size;

import '../../helpers/folds.dart';
import '../../helpers/page_sweep.dart';
import '../../helpers/pages.dart';

/// The inside of an ordinary foldable.
void main() {
  testPages(
    '852x883, a fold across,',
    const Size(852, 883),
    features: [foldAcross(const Size(852, 883))],
    texts: textSettings,
  );
  testPages(
    '852x883, a fold down,',
    const Size(852, 883),
    features: [foldDown(const Size(852, 883))],
    texts: textSettings,
  );
  testPages(
    '852x883, a fold near the top, where all stands below it,',
    const Size(852, 883),
    features: [foldAcross(const Size(852, 883), y: 60)],
    texts: textSettings,
  );
}
