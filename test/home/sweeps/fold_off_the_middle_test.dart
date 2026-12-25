import 'package:flutter/widgets.dart' show Rect, Size;

import '../../helpers/folds.dart';
import '../../helpers/page_sweep.dart';
import '../../helpers/pages.dart';

/// Folds that leave the parts unlike each other, and a hinge.
void main() {
  testPages(
    '655x679, a fold near the right, with a part narrower than a cover,',
    const Size(655, 679),
    features: [foldDown(const Size(655, 679), x: 655 * .75)],
    texts: textSettings,
  );
  testPages(
    '1114x720, a hinge down,',
    const Size(1114, 720),
    features: [fold(const Rect.fromLTWH(540, 0, 34, 720), hinge: true)],
    texts: textSettings,
  );
  testPages(
    '411x960, a fold near the top,',
    const Size(411, 960),
    features: [foldAcross(const Size(411, 960), y: 100)],
    texts: textSettings,
    // The line of Flutter's title is higher than its bar, which begins at this fold.
    except: const {'a licence'},
  );
}
