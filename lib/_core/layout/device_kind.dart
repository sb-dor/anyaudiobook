import 'dart:ui' show DisplayFeatureType;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What the app calls the device it runs on, in words to the user. Never for layout: that goes by
/// the window alone.
enum DeviceKind { phone, tablet, mac }

/// The shortest side of an Android screen from which it is a tablet's, as Android has it.
const double _androidTabletSide = 600;

/// The same for iOS. Higher, because the inner screen of a folding iPhone is 669 wide, and the
/// smallest iPad 744.
const double _iosTabletSide = 700;

/// The device [context] is shown on. An unfolded phone is still a phone.
DeviceKind deviceKindOf(BuildContext context) {
  // An unfolded Android phone is as wide as a tablet, but its screen has a fold.
  final folds = MediaQuery.displayFeaturesOf(context).any(
    (feature) =>
        feature.type == DisplayFeatureType.fold || feature.type == DisplayFeatureType.hinge,
  );
  // The screen, not the window: a tablet in split screen stays a tablet.
  final display = View.of(context).display;
  final side = display.size.shortestSide / display.devicePixelRatio;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android =>
      side >= _androidTabletSide && !folds ? DeviceKind.tablet : DeviceKind.phone,
    TargetPlatform.iOS => side >= _iosTabletSide ? DeviceKind.tablet : DeviceKind.phone,
    _ => DeviceKind.mac,
  };
}
