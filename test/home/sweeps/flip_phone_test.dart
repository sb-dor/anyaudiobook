import 'package:flutter/widgets.dart' show Size;

import '../../helpers/folds.dart';
import '../../helpers/page_sweep.dart';
import '../../helpers/pages.dart';

/// Where a fold leaves less: a flip phone, and low windows.
void main() {
  testPages(
    '411x960, a fold across,',
    const Size(411, 960),
    features: [foldAcross(const Size(411, 960))],
    texts: textSettings,
  );
  testPages(
    '411x960, a fold above the middle,',
    const Size(411, 960),
    features: [foldAcross(const Size(411, 960), y: 380)],
    texts: textSettings,
  );
  testPages(
    '844x390, a fold across,',
    const Size(844, 390),
    features: [foldAcross(const Size(844, 390))],
    texts: textSettings,
  );
  testPages(
    '844x390, a fold down,',
    const Size(844, 390),
    features: [foldDown(const Size(844, 390))],
    texts: textSettings,
  );
}
