import 'package:flutter/widgets.dart' show Size;

import '../../helpers/page_sweep.dart';

/// High enough for tabs at the bottom, and a fold down the middle would meet the middle one.
void main() => testSmallWindow(const Size(590, 710));
