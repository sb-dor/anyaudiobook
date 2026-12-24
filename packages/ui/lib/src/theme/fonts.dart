import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the licences of the fonts to the app's licence page: the Open Font License travels with the
/// font, and Flutter lists only the licences of packages by itself. Call once, at startup.
void registerFontLicenses() => LicenseRegistry.addLicense(() async* {
  for (final font in const [AppFonts.interface, AppFonts.reading]) {
    final text = await rootBundle.loadString('packages/${AppFonts.package}/fonts/$font-OFL.txt');
    yield LicenseEntryWithLineBreaks([font], text);
  }
});

/// The fonts shipped in this package. A `TextStyle` names one together with `package: package`.
abstract final class AppFonts {
  static const String package = 'ui';

  /// The interface.
  static const String interface = 'Onest';

  /// Book text.
  static const String reading = 'Literata';
}
