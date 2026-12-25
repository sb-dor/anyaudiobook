import 'package:flutter/widgets.dart' show Size;

import '../../helpers/page_sweep.dart';
import '../../helpers/pages.dart';

/// Phones upright and on their side, and the smallest window.
void main() {
  for (final size in const [Size(320, 320), Size(360, 640), Size(640, 360), Size(412, 915)]) {
    testPages('${size.width.round()}x${size.height.round()}', size, texts: textSettings);
  }
}
