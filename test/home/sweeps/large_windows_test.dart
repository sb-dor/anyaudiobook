import 'package:flutter/widgets.dart' show Size;

import '../../helpers/page_sweep.dart';
import '../../helpers/pages.dart';

/// The folding iPhone, tablets and computers.
void main() {
  for (final size in const [Size(466, 678), Size(951, 669), Size(1180, 820), Size(1440, 900)]) {
    testPages('${size.width.round()}x${size.height.round()}', size, texts: textSettings);
  }
}
